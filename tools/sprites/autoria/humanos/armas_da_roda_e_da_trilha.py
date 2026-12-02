"""Peças desenhadas entre a palma e os dedos nas cinco vistas da roda e da trilha."""
from math import hypot
from animar import Art, Limb

# Coordenadas da palma na matriz de corpo, medidas da esquerda e do topo.
MAO_NAVALHA = {
    'livre': {'S':(.10,.62),'SE':(.13,.62),'L':(.40,.62),'NE':(.88,.62),'N':(.91,.62)},
    'guarda_armada': {'S':(.10,.60),'SE':(.10,.60),'L':(.095,.60),'NE':(.095,.60),'N':(.10,.60)},
    'combate': {'S':(.31,.40),'SE':(.94,.40),'L':(.95,.39),'NE':(.95,.39),'N':(.94,.37)},
}
MAO_ARCO = {'S':(.90,.65),'SE':(.90,.65),'L':(.52,.65),'NE':(.20,.65),'N':(.12,.65)}

def ponto(box, uv):
    x,y,w,h = box
    return x+w*uv[0], y+h*uv[1]

def navalha(vista, banco, box):
    """Cabo de chifre, pino de latão e pequena lâmina exposta da navalha dobrável."""
    art = Art()
    x,y = ponto(box, MAO_NAVALHA[banco][vista])
    if banco == 'combate':
        dx,dy = ((5, -4) if vista == 'S' else (12, -5) if vista != 'N' else (9, -4))
    elif banco == 'guarda_armada':
        dx,dy = (-9, 4)
    else:
        dx,dy = ((-5, 9) if vista in ('S','SE') else (5, 8))
    tamanho = hypot(dx,dy)
    ux,uy = dx/tamanho,dy/tamanho
    pivo = (x+ux*2.1,y+uy*2.1)
    cabo = (x-ux*2.4+uy*1.8,y-uy*2.4-ux*1.8)
    ponta = (x+dx,y+dy)
    art.line([cabo,(x,y),pivo],'#432f31',2.5)
    art.line([cabo,(x,y),pivo],'#957346',1.)
    fio = Limb(pivo,ponta)
    fio.patch(art,[(0,.7),(.49,1.55),(.82,1.6),(1.02,.25),(.86,-.35),(.30,-.5),(0,-.6)],
              '#bfc9c2','#3b4650')
    fio.line(art,[(.24,.8),(.62,1.15),(.86,.97)],'#fbebce',1.)
    art.oval(*pivo,.8,.8,'#cd9b56')
    return art.finish()

def arma_em_repouso(classe,vista,box):
    if classe == 'capoeirista':
        return navalha(vista,'livre',box)
    # O arco baixa durante a caminhada. Só o punho e a pequena porção de couro
    # ficam sob os dedos; a vareta recurva se destaca da perna sem tocar o chão.
    x,y = ponto(box, MAO_ARCO[vista])
    sinal = -1 if vista in ('N', 'NE') else 1
    art = Art()
    def p(u,v):
        return x+sinal*u, y+v
    vareta = [p(-2,-18),p(1,-15),p(3,-11),p(2.6,-7),p(.4,-2.4),p(0,0),
              p(-.3,3),p(-1.9,8),p(-4.1,12),p(-7.,15),p(-8.2,17)]
    art.line([vareta[0],p(-5.3,.1),vareta[-1]],'#665546',.8)
    art.line(vareta,'#4a3430',2.3)
    art.line(vareta[0:6],'#b48050',1.05)
    art.line(vareta[7:],'#a96d42',1.0)
    art.line([p(.2,-2),p(-.35,2.5)],'#563e35',2.1)
    art.line([p(.3,-1),p(1,-.2)],'#c28d68',.8)
    return art.finish()
