"""Ornamentos, insígnias e retratos usados no HUD e nos diálogos."""
import math, hashlib
from PIL import Image, ImageDraw, ImageFilter
from elenco import CAST, model
from raster import ROOT, packed, render
BASE=ROOT/'assets/interface'
def panel(size):
    w,h=size; im=Image.new('RGBA',size);d=ImageDraw.Draw(im)
    def points(p,k):return [(p+k,p),(w-1-p-k,p),(w-1-p,p+k),(w-1-p,h-1-p-k),(w-1-p-k,h-1-p),(p+k,h-1-p),(p,h-1-p-k),(p,p+k)]
    d.polygon(points(0,8),fill='#2d3030',outline='#574d43')
    d.polygon(points(1,7),fill='#c8a66b')
    d.polygon(points(3,6),fill='#172d32')
    d.line(points(6,4)+[points(6,4)[0]],fill='#456164',width=1)
    d.line([(10,4),(min(62,w-10),4)],fill='#e2bd7a',width=2)
    for xx in [8,w-9]:
        for yy in [8,h-9]:d.point((xx,yy),fill='#c0a075')
    return im
def icons():
    im=Image.new('RGBA',(40*5,40))
    for i in range(5):
        art=Image.new('RGBA',(40,40));d=ImageDraw.Draw(art)
        brass='#efcc86'; light='#f9e4aa'; ink='#4b4b48'; coral='#d98a66'; jade='#88c1ac'
        def line(p,c,w):d.line(p,fill=c,width=w,joint='curve')
        if i==0:
            for y in [16,22,28]:line([(4,y),(14+(y%4),y-3)],jade,2)
            d.polygon([(11,27),(25,10),(33,8),(31,15),(17,30)],fill=brass,outline=ink)
            line([(16,22),(27,11)],light,2);line([(13,25),(19,30)],coral,3)
        elif i==1:
            for a in (-.58,0,.58):
                dx,dy=math.sin(a),-math.cos(a);x,y=20+dx*20,30+dy*20
                line([(20,30),(x,y)],brass,3);d.polygon([(x,y-4),(x+3,y+1),(x,y+4),(x-3,y+1)],fill=light)
            line([(14,31),(25,31)],coral,3)
        elif i==2:
            d.polygon([(20,3),(22,12),(27,8),(26,17),(32,20),(24,23),(21,30),(14,27),(10,20),(15,14)],fill=coral)
            d.polygon([(21,10),(23,19),(20,24),(16,20)],fill=light)
            line([(13,27),(24,31),(21,35),(10,31),(13,27)],brass,2)
        elif i==3:
            d.polygon([(25,6),(28,10),(23,23),(15,27),(10,31),(4,31),(5,27),(13,22),(17,19),(21,10)],fill=jade,outline=brass)
            for j in range(3):line([(6,11+j*4),(13+j*2,10+j*4)],light,2)
            line([(17,19),(22,21)],brass,2)
        else:
            d.polygon([(16,9),(24,9),(24,16),(29,23),(29,29),(25,33),(15,33),(11,29),(11,23),(16,16)],fill=jade,outline=light)
            d.polygon([(13,24),(27,24),(27,29),(24,31),(16,31),(13,28)],fill=coral)
            d.rectangle((15,6,25,10),fill=brass);line([(15,21),(14,25)],light,2)
        im.paste(art,(i*40,0),art)
    im.save(BASE/'habilidades.png')
def badge(name):
    im=Image.new('RGBA',(104,104));d=ImageDraw.Draw(im)
    d.ellipse((1,1,102,102),fill='#b58c56',outline='#524338',width=2)
    d.ellipse((5,5,98,98),fill='#365759',outline='#eed59a',width=1)
    d.ellipse((9,9,94,94),outline='#759188',width=1)
    for i in range(48):
        a=i*math.tau/48
        d.line([(52+math.cos(a)*43,52+math.sin(a)*43),(52+math.cos(a)*(39 if i%3 else 35),52+math.sin(a)*(39 if i%3 else 35))],fill='#62807a')
    fig,_=render(packed(model(name,0)),(104,104),-.32,.105,120,(52,202))
    mask=Image.new('L',im.size);ImageDraw.Draw(mask).ellipse((8,8,95,95),fill=255)
    from PIL import ImageChops
    fig.putalpha(ImageChops.multiply(mask,fig.getchannel('A')));im.alpha_composite(fig)
    return im
def saveimports():
    for p in BASE.glob('*.png'):
        resource='res://'+str(p.relative_to(ROOT)); dst='res://.godot/imported/'+p.name+'-'+hashlib.md5(resource.encode()).hexdigest()+'.ctex'
        template=(ROOT/'assets/sprites/atirador.png.import').read_text()
        s='\n'.join(l for l in template.split('\n') if not l.startswith('uid='))
        s=s.replace('res://.godot/imported/atirador.png-43939cc3bb25efaa1a6b3b0d08f6bdb6.ctex',dst).replace('res://assets/sprites/atirador.png',resource).replace('detect_3d/compress_to=1','detect_3d/compress_to=0')
        (BASE/(p.name+'.import')).write_text(s)
if __name__=='__main__':
    for n,size in [('estado',(282,88)),('missao',(374,99)),('barra',(362,75)),('atalho',(54,54))]:
        panel(size).save(BASE/(n+'.png'))
    icons()
    for name in CAST:badge(name).save(BASE/(name+'.png'))
    saveimports()
