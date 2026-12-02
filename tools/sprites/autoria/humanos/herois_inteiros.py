"""Anima a figura integral a partir das cinco vistas de cada figurino.

A nuca, a gola e os ombros pertencem ao mesmo desenho. As botas são
preservadas na matriz; caminhar e sentar articulam os apoios inferiores.
A matriz de combate já inclui o objeto segurado e o gesto da classe.
"""
from functools import lru_cache
from math import cos, pi
from pathlib import Path
from statistics import median
from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageOps

RAIZ = Path(__file__).with_name('matrizes-corpo')
CLASSES = ('espadachim', 'mago', 'arqueiro', 'acolito', 'capoeirista')
VISTAS = ('L', 'SE', 'S', 'SE', 'L', 'NE', 'N', 'NE')
ALTURA = {'espadachim':92, 'mago':91, 'arqueiro':90, 'acolito':91, 'capoeirista':91}
PLANOS = ('Equipamento distante', 'Perna distante', 'Perna próxima',
          'Figura integral e gesto', 'Equipamento e dedos')
ESPACO = (128,128)
SOLA = 107
ORIENTACAO = {'S':(0,1),'SE':(.707,.707),'L':(1,0),'NE':(.707,-.707),'N':(0,-1)}
R = Image.Resampling

def vazia():
    return Image.new('RGBA', ESPACO)

def lim(v):
    return max(0.0,min(1.0,v))

def rampa(a,b,x):
    t=lim((x-a)/(b-a))
    return t*t*(3-2*t)

def box_art(im):
    return im.getchannel('A').point(lambda a:255 if a>=45 else 0).getbbox()

def juntar(planos):
    im=vazia()
    for parte in planos:
        im.alpha_composite(parte)
    return im

def transladar(im,x,y):
    return im.transform(ESPACO,Image.Transform.AFFINE,(1,0,-x,0,1,-y),R.BICUBIC)

def limpar(im):
    # A interpolação bicúbica não deve depositar pixels quase invisíveis no piso.
    alfa=im.getchannel('A').point(lambda a:0 if a<10 else a)
    im.putalpha(alfa)
    return im

def contato(alfa):
    """Centro das duas botas na faixa da sola, independente de gola/arma/cauda."""
    bb=alfa.getbbox()
    xs=[]
    for y in range(max(bb[1],bb[3]-5),bb[3]):
        xs.extend(x for x in range(bb[0],bb[2]) if alfa.getpixel((x,y))>110)
    return median(xs) if xs else (bb[0]+bb[2]-1)*.5

@lru_cache(200)
def base(classe,vista,cabelo,roupa,banco):
    fonte = banco
    if banco == 'guarda_armada':
        fonte = 'guarda' if classe == 'capoeirista' else 'combate'
    p=RAIZ/classe/f'c{cabelo}-r{roupa}'/fonte/(vista+'.png')
    with Image.open(p) as src:
        img=src.convert('RGBA')
    # As poses redesenhadas têm a mesma escala de crânio em pé, na ginga, no chute e sentadas.
    fatores = {
        'capoeirista': {'guarda': .83, 'guarda_armada': .83, 'chute': .885, 'combate': .91, 'sentar': .61},
        'arqueiro': {'guarda': .93, 'guarda_armada': 1.07, 'combate': 1.07, 'soltura': 1.10, 'sentar': .77},
    }
    fator = fatores.get(classe, {}).get(banco, .70 if banco == 'sentar' else .945 if banco in ('combate', 'guarda') else 1.)
    altura=round(ALTURA[classe]*fator)
    escala=min(altura/img.height,100/img.width)
    img=img.resize((max(1,round(img.width*escala)),round(img.height*escala)),R.LANCZOS)
    alfa=img.getchannel('A')
    apoio=contato(alfa)
    apoio_central=.65*apoio + .35*(img.width-1)*.5
    x=max(12,min(116-img.width,round(64-apoio_central)))
    if classe == 'capoeirista' and banco == 'combate':
        # Reserve a extensão do punho, da navalha e do avanço do tronco no mesmo quadro.
        x=min(x,104-img.width)
    y=SOLA-img.height
    out=vazia()
    out.alpha_composite(img,(x,y))
    box=(x,y,img.width,img.height)
    if classe == 'capoeirista' and banco in ('guarda_armada', 'combate'):
        from armas_da_roda_e_da_trilha import navalha
        out.alpha_composite(navalha(vista,banco,box))
    return out, box

@lru_cache(256)
def planos_passo(classe,vista,cabelo,roupa):
    im,(x,y,w,h)=base(classe,vista,cabelo,roupa,'livre')
    longa=classe=='acolito'
    j=y+round(h*(.72 if longa else .63))
    alfa=im.getchannel('A')
    # O vale entre botas na linha da canela separa os apoios nos ângulos abertos.
    lower=int(y+h*.87)
    candidatos=list(range(max(1,x+round(w*.29)),min(127,x+round(w*.72)))) or [64]
    def separacao(k):
        tinta=sum(alfa.getpixel((k,b)) for b in range(lower,SOLA-3))
        return tinta+abs(k-(x+w*.5))*.8
    costura=min(candidatos,key=separacao)
    frente=im.copy();traseira=im.copy()
    mascara=Image.new('L',ESPACO)
    desenhar=ImageDraw.Draw(mascara)
    for linha in range(128):
        avanco=(.09 if vista=='SE' else -.08 if vista=='NE' else 0)*w*rampa(lower,SOLA,linha)
        k=round(costura+avanco)
        desenhar.line((0,linha,k-1,linha),fill=255)
    traseira.putalpha(ImageChops.multiply(alfa,mascara))
    frente.putalpha(ImageChops.multiply(alfa,ImageOps.invert(mascara)))
    if vista=='L':
        # Em perfil uma bota encobre a outra. A sola do pé próximo é desenhada inteira.
        frente=im.copy()
        traseira=ImageEnhance.Brightness(frente).enhance(.8)
        traseira.putalpha(alfa)
    for perna in (traseira,frente):
        ImageDraw.Draw(perna).rectangle((0,0,127,j-2),fill=0)
    corpo=im.copy()
    ImageDraw.Draw(corpo).rectangle((0,j+2,127,127),fill=0)
    return corpo,traseira,frente,j

def malha(im,campo):
    # Os quatro lados de cada quadrilátero continuam nas células vizinhas.
    pontos=(0,12,24,36,44,52,60,68,76,84,92,100,108,116,128)
    uv={}
    for y in pontos:
        for x in pontos:
            dx,dy=campo(x,y)
            uv[x,y]=(x-dx,y-dy)
    quadros=[]
    for a,b in zip(pontos,pontos[1:]):
        for x,z in zip(pontos,pontos[1:]):
            q=uv[x,a]+uv[x,b]+uv[z,b]+uv[z,a]
            quadros.append(((x,a,z,b),q))
    return im.transform(ESPACO,Image.Transform.MESH,quadros,R.BICUBIC)

def mover_segmento(im,origem,fim,novo_origem,novo_fim):
    ax,ay=origem; bx,by=fim; cx,cy=novo_origem; ex,ey=novo_fim
    u,v=bx-ax,by-ay; p,q=ex-cx,ey-cy
    lp=(p*p+q*q)**.5; lu=(u*u+v*v)**.5
    if lp<.01 or lu<.01:return vazia()
    pu,qu=p/lp,q/lp; uu,vu=u/lu,v/lu
    m00=uu*pu*lu/lp+vu*qu; m01=uu*qu*lu/lp-vu*pu
    m10=vu*pu*lu/lp-uu*qu; m11=vu*qu*lu/lp+uu*pu
    return im.transform(ESPACO,Image.Transform.AFFINE,
        (m00,m01,ax-m00*cx-m01*cy,m10,m11,ay-m10*cx-m11*cy),R.BICUBIC)

def sentar_perna(perna,j,frente,prof,sinal,t):
    bb=box_art(perna)
    if not bb:return vazia()
    cx=(bb[0]+bb[2]-1)*.5
    k=round(j+(SOLA-j)*.44)
    alfa=perna.getchannel('A')
    def linha(y,normal):
        xs=[x for x in range(bb[0],bb[2]) if alfa.getpixel((x,y))>65]
        return (sum(xs)/len(xs)) if xs else normal
    xh=linha(j+2,cx);xk=linha(k,cx);xf=contato(alfa)
    topo=(xh,j);joelho=(xk,k);pe=(xf,SOLA-1)
    novo_topo=(xh,j+21*t)
    novo_joelho=(xk+(frente*13+sinal*(6+abs(prof)*4))*t,k-(3+prof)*t)
    novo_pe=(xf+(frente*16+sinal*(5+abs(prof)*3))*t,SOLA-1)
    coxa=perna.copy();bota=perna.copy()
    ImageDraw.Draw(coxa).rectangle((0,k+3,127,127),fill=0)
    ImageDraw.Draw(bota).rectangle((0,0,127,k-3),fill=0)
    out=mover_segmento(coxa,topo,joelho,novo_topo,novo_joelho)
    out.alpha_composite(mover_segmento(bota,joelho,pe,novo_joelho,novo_pe))
    return out

def arma_repouso(classe,vista,box,linha,frente,prof):
    # A pega usa as coordenadas relativas da mão na matriz do traje.
    import animar as art
    x,y,w,h=box
    eq=art.Art(); dedos=art.Art()
    d={'S':2,'SE':1,'L':0,'NE':7,'N':6}[vista]
    for mao in ((-1,1) if classe=='espadachim' else (1,)):
        lateral=(.14 if mao<0 else .86)
        if vista=='L':lateral=.57 if mao==1 else .4
        elif vista=='SE':lateral=.35 if mao==-1 else .84
        elif vista=='NE':lateral=.79 if mao==-1 else .31
        elif vista=='N':lateral=1-lateral
        px=x+w*lateral
        py=y+h*(.70 if classe=='arqueiro' else .67)
        def proj(p):
            r,f,z=p
            return px+r*prof+f*frente,py+(f*prof-r*frente)*.36-z*.92
        maos={-1:((0,0,0),)*3,1:((0,0,0),)*3}
        art.weapon(eq,classe,mao,maos,proj,'repouso',0,0,d)
        art.finger_over(dedos,classe,mao,maos,proj,'repouso',True,d)
    equip=eq.finish();equip.alpha_composite(dedos.finish())
    return equip

def registrar(planos,corpo=None):
    if corpo is None:corpo=juntar(planos)
    bb=box_art(corpo)
    if not bb:raise ValueError('Quadro de personagem vazio')
    # O apoio visível coincide com a origem do Sprite3D em todos os estados.
    dy=SOLA-bb[3]
    return [limpar(transladar(p,0,dy) if dy else p.copy()) for p in planos]

def camadas(classe,d,estado,i,equipado,cabelo,roupa):
    if classe=='capoeirista':
        from capoeira import usa_articulacao, camadas as rodar
        if usa_articulacao(estado,i,equipado):
            return rodar(d,estado,i,equipado,cabelo,roupa)
    vista=VISTAS[d]
    luta=estado in ('guarda','acao') or (estado=='queda' and i>=1)
    armado=equipado and luta
    chave=('combate' if armado else 'guarda') if luta else 'livre'
    if classe in ('arqueiro', 'capoeirista'):
        if estado in ('guarda', 'queda'):
            chave = 'guarda_armada' if equipado else 'guarda'
        elif estado == 'acao':
            if classe == 'capoeirista':
                chave = ('combate' if equipado else 'chute') if i in (2, 3) else ('guarda_armada' if equipado else 'guarda')
            elif equipado:
                chave = 'soltura' if i in (2, 3) else 'combate'
            else:
                chave = 'guarda'
    if estado=='sentar' and i>=1:chave='sentar'
    figura,box=base(classe,vista,cabelo,roupa,chave)
    lado,prof=ORIENTACAO[vista]
    x,y,w,h=box
    planos=[vazia() for _ in PLANOS]
    fy=0.
    if estado=='andar':
        corpo,longe,perto,j=planos_passo(classe,vista,cabelo,roupa)
        ciclo=(1.,.40,-.44,-1.,-.40,.44)[i]
        fy=(0,-.65,-1.25,0,-.65,-1.25)[i]
        for n,(perna,sinal,fase) in enumerate(((longe,-1,3),(perto,1,0))):
            sobe=(0,0,.4,2.5,4.7,2.8)[(i+fase)%6]
            def campo(px,py):
                t=rampa(j-2,SOLA,py)
                return t*(lado*ciclo*sinal*10), fy*(1-t)+t*(prof*ciclo*sinal*3.9-sobe)
            planos[1+n]=malha(perna,campo)
        def balanco(px,py):
            lateral=(px-64)/max(10.,w*.5)
            area=rampa(y+h*.30,y+h*.57,py)*(1-rampa(y+h*.64,y+h*.84,py))
            return -ciclo*area*lado*lateral*1.9,fy-ciclo*area*prof*lateral*1.65
        planos[3]=malha(corpo,balanco)
    elif estado=='sentar':
        if i==0:
            corpo,longe,perto,j=planos_passo(classe,vista,cabelo,roupa)
            t=.30;fy=21*t
            planos[1]=sentar_perna(longe,j,lado,prof,-1,t)
            planos[2]=sentar_perna(perto,j,lado,prof,1,t)
            planos[3]=transladar(corpo,0,fy)
        else:
            suspensao=(0.,-4.4,0.,-.8)[i]
            def repousar(px,py):
                peso=1.-rampa(y+h*.42,SOLA,py)
                return 0.,suspensao*peso
            planos[3]=malha(figura,repousar) if suspensao else figura
    else:
        respiracao=(0.,-.65,-1.15,-.35)[i%4]
        if estado=='acao':along=(-2.5,-5.5,7.5,4.4,.5)[i];flexao=(1.5,4.,-1.3,1.2,1.4)[i]
        elif estado=='guarda':along=(-.6,-.15,.65,.25)[i];flexao=1.+respiracao
        elif estado=='dano':along=(-2.,-7.2,-2.5)[i];flexao=(-.7,-2.5,.6)[i]
        elif estado=='queda':along=(0.,-2.,-4.,-7.)[i];flexao=i*.9
        else:along=0.;flexao=respiracao
        def gesto(px,py):
            vert=1-rampa(y+h*.57,SOLA-1,py)
            # A cabeça inteira gira com o ombro. O eixo é a perna de apoio.
            alcance=0.
            if estado in ('acao','guarda'):
                braco=rampa(y+h*.22,y+h*.36,py)*(1-rampa(y+h*.55,y+h*.72,py))
                lado_braco=rampa(.36,.80,(px-x)/max(1,w)) if lado else .65
                fase=(-3.,-6.,3.4,.6,-2.)[i] if estado=='acao' else -3.4
                alcance=braco*lado_braco*fase
            if classe == 'capoeirista' and estado == 'guarda':
                # O apoio alterna de lado. O punho dianteiro protege a mandíbula durante a ginga.
                balanco = (0., 3.2, .4, -3.2)[i]
                return vert * (balanco * prof + along * lado), vert * (flexao + .50 * balanco * lado)
            return (along*vert+alcance)*lado, (flexao+along*prof*.32)*vert+alcance*prof*.52
        corpo=malha(figura,gesto) if along or flexao else figura
        if estado=='queda' and i:
            corpo=corpo.rotate((15,47,81)[i-1],R.BICUBIC,center=(64,74))
        planos[3]=corpo
        fy=flexao
    corpo=juntar(planos)
    if equipado and not armado and estado not in ('queda','sentar','guarda','acao'):
        if classe in ('capoeirista', 'arqueiro'):
            from armas_da_roda_e_da_trilha import arma_em_repouso
            equipamento=arma_em_repouso(classe, vista, box)
        else:
            equipamento=arma_repouso(classe,vista,box,i,lado,prof)
        planos[4]=transladar(equipamento,0,fy*.68)
    planos=registrar(planos,corpo)
    if d in (3,4,5):planos=[ImageOps.mirror(im) for im in planos]
    return planos
