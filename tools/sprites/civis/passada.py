"""Membros dos moradores recortados da pintura original (tela de autoria em 2×)."""
from PIL import Image, ImageChops, ImageDraw, ImageEnhance

ESCALA = 2
SOLA = 107
ONDAS = (.94, .59, -.40, -.94, -.59, .40)

# A mão já ocupada acompanha a peça que segura. A outra mantém o balanço.
# Índices anatômicos 0 = direita, 1 = esquerda na vista frontal.
OCUPADA = {"querino": 0, "jornaleiro": 1, "feirante": 1, "venancio": 0,
           "henriqueta": 0}
PUNHO = {"desperto_2": .605, "venancio": .57, "querino": .635,
         "hipolito_mago": .60, "menino": .61, "tia_simoa": .645}


def bordas(alfa, y):
    faixa = alfa.crop((0, round(y), alfa.width, round(y)+1)).point(lambda a: 255 if a>105 else 0)
    bb = faixa.getbbox()
    return (bb[0],bb[2]-1) if bb else (64*ESCALA-1,64*ESCALA+1)


def corte_da_barra(base, topo, altura, corte):
    """Nas vestes compridas só a bota que aparece sob a bainha pode se separar."""
    if (corte-topo)/altura < .75:
        return corte
    a = base.getchannel('A')
    anterior = None
    maior, melhor = 0, corte
    for linha in range(round(max(corte,topo+.78*altura)), SOLA-2):
        lo,hi = bordas(a,linha*ESCALA)
        largura = (hi-lo)/ESCALA
        if anterior is not None and anterior-largura > maior:
            maior, melhor = anterior-largura, linha-1
        anterior = largura
    return max(corte,melhor) if maior>=3. else corte


def perna_de_perfil(base, corte, altura):
    """Uma canela e uma ponta. Elimina a bota distante incluída na pintura de lado."""
    pe = base.copy()
    tinta = ImageDraw.Draw(pe)
    tinta.rectangle((0,0,pe.width,round((corte-3)*ESCALA)),fill=0)
    alfa = pe.getchannel('A')
    lo,hi = bordas(alfa,(SOLA-4)*ESCALA)
    eixo = (lo+hi)*.5
    for y in range(round((corte-3)*ESCALA),SOLA*ESCALA+3):
        lo,hi = bordas(alfa,y)
        t = min(1.,max(0.,(y/ESCALA-SOLA+9)/7))
        largura = round(altura*(.124+.033*t)*ESCALA)
        inicio = max(lo,min(hi-largura+1,round(eixo-largura*.46)))
        tinta.line((0,y,inicio-1,y),fill=0)
        tinta.line((inicio+largura,y,pe.width,y),fill=0)
    return [pe,ImageEnhance.Brightness(pe).enhance(.80)]


def mangas(nome, vista, base, tronco, topo, altura):
    base128 = base.resize((128,128),Image.Resampling.LANCZOS)
    alfa = base128.getchannel('A')
    punho = topo+altura*PUNHO.get(nome,.64)
    lo,hi = bordas(alfa,punho)
    perfil = vista=='E'
    peito = (lo+hi)*.5
    ocupada = OCUPADA.get(nome)
    lados = []
    recortes = []
    for anatomico in range(2):
        # O perfil do cavalheiro mostra a maleta e a alça como um volume só;
        # o jornal, guarda-sol e caderno ficam solidários ao punho desenhado.
        if anatomico==ocupada or (perfil and ocupada==0):
            continue
        esquerdo = (anatomico==0) == (vista in ('S','SE','E'))
        sinal = -1 if esquerdo else 1
        mira = peito+1 if perfil else (lo+2.3 if esquerdo else hi-2.3)
        if perfil and anatomico==1:
            continue
        # A palma é procurada sob a bainha da manga. A distância ao alvo
        # também limita a procura nos trajes que têm vivo de cor quente.
        candidatos=[]
        for y in range(round(punho)-4,round(punho)+5):
            for x in range(round(mira)-4,round(mira)+5):
                r,g,b,a = base128.getpixel((x,y))
                if a>174 and r>71 and r>g*1.14 and g>b*1.05:
                    candidatos.append((abs(x-mira)+1.2*abs(y-punho),x,y))
        if candidatos:
            _, px, py = min(candidatos)
        else:
            px,py = mira,punho
        sy = topo+altura*.39
        sx = px if perfil else px-sinal*3.2
        ey = sy+(py-sy)*.52
        ex = (sx+px)*.5+.5*sinal
        mascara=Image.new('L',base.size)
        pincel=ImageDraw.Draw(mascara)
        for y in range(round((sy-2)*ESCALA),round((py+4)*ESCALA)):
            linha=y/ESCALA
            t=max(0.,min(1.,(linha-sy)/(py-sy)))
            x=sx+(ex-sx)*min(1.,t*2)+(px-ex)*max(0.,t*2-1.)
            raio=(4.2-.55*t)*altura/92
            if linha<sy: raio*=max(.2,1.-(sy-linha)*.32)
            if linha>py+1: raio*=max(.3,1.-(linha-py-1)*.21)
            pincel.line((round((x-raio)*ESCALA),y,round((x+raio)*ESCALA),y),fill=255)
        braco=base.copy()
        braco.putalpha(ImageChops.multiply(base.getchannel('A'),mascara))
        lados.append((anatomico,braco,sy,ey,py))
        recortes.append(mascara)
        if perfil and ocupada is None:
            lados.append((1,ImageEnhance.Brightness(braco).enhance(.79),sy,ey,py))
    if not lados:
        return tronco, lados
    recorte=recortes[0] if len(recortes)==1 else ImageChops.lighter(*recortes)
    fundo=tronco.copy()
    fundo.putalpha(ImageChops.subtract(tronco.getchannel('A'),recorte))
    orig,mask,dst=tronco.load(),recorte.load(),fundo.load()
    for y in range(round((topo+altura*.35)*ESCALA),round((punho+9)*ESCALA)):
        gravada=[x for x in range(30*ESCALA,99*ESCALA) if orig[x,y][3]>110 and not mask[x,y]]
        if not gravada:
            continue
        lo,hi=min(gravada)-ESCALA,max(gravada)+ESCALA
        if perfil:
            lo,hi=round((peito-6)*ESCALA),round((peito+7)*ESCALA)
        for x in range(lo,hi+1):
            if mask[x,y] and orig[x,y][3]>74:
                amostra=min(gravada,key=lambda p:abs(x-p))
                cor=orig[amostra,y]
                dst[x,y]=tuple(round(c*.91) for c in cor[:3])+(cor[3],)
    return fundo,lados


def deslocar_manga(im, juntas):
    # Inversão por faixas horizontais mantém o cotovelo preso ao ombro e os
    # detalhes dos dedos juntos, inclusive no instante em que o braço cruza o corpo.
    pontos=[(0.,juntas[0][1])]+list(juntas)+[(128.,juntas[-1][1])]
    malha=[]
    for (a,(ax,ay)),(b,(bx,by)) in zip(pontos,pontos[1:]):
        ini=round((a+ay)*ESCALA) if a else 0
        fim=round((b+by)*ESCALA) if b!=128. else 256
        if fim>ini:
            malha.append(((0,ini,256,fim),tuple(n*ESCALA for n in (-ax,a,-bx,b,128-bx,b,128-ax,a))))
    return im.transform(im.size,Image.Transform.MESH,malha,Image.Resampling.BICUBIC)


def caminhar_tronco(tronco, bracos, vista, direcao, fase, sobe):
    dx,dy=direcao
    move=Image.Transform.AFFINE
    tronco=tronco.transform(tronco.size,move,(1,0,0,0,1,-sobe*ESCALA),Image.Resampling.BICUBIC)
    longe=Image.new('RGBA',tronco.size)
    perto=Image.new('RGBA',tronco.size)
    for anatomico,braco,sy,ey,py in bracos:
        onda=-ONDAS[(fase+3*anatomico)%6]
        cot=(dx*4.0*onda,sobe-dy*1.50*onda)
        pun=(dx*8.6*onda,sobe-dy*4.0*onda-max(0.,onda)*1.25)
        camada=deslocar_manga(braco,((sy,(0.,sobe)),(ey,cot),(py,pun)))
        plano=longe if vista not in ('S','N') and anatomico==1 else perto
        plano.alpha_composite(camada)
    longe.alpha_composite(tronco)
    longe.alpha_composite(perto)
    return longe


def apoiar(im):
    bb=im.getchannel('A').point(lambda a: 255 if a>=32 else 0).getbbox()
    if bb is None or bb[3]==SOLA:
        return im
    ajustada=Image.new('RGBA',im.size)
    ajustada.paste(im,(0,SOLA-bb[3]))
    return ajustada
