"""Primitivas editáveis em metros, trianguladas para o GLB e para os sprites."""
import math
import struct
import json
from pathlib import Path


def sub(a, b):
    return tuple(x-y for x, y in zip(a, b))


def cross(a, b):
    return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])


def norm(v):
    length = math.sqrt(sum(x*x for x in v)) or 1
    return tuple(x/length for x in v)


def rgb(hex_color):
    return tuple(bytes.fromhex(hex_color.lstrip('#')))


class Mesh:
    def __init__(self):
        self.faces = []

    def triangle(self, a, b, c, color):
        self.faces.append((a, b, c, color))

    def quad(self, a, b, c, d, color):
        self.triangle(a, b, c, color)
        self.triangle(a, c, d, color)

    def box(self, center, size, color):
        points = [tuple(c + (t-.5)*s for c,t,s in zip(center,(x,y,z),size))
                  for x in (0,1) for y in (0,1) for z in (0,1)]
        for corners in ((0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)):
            self.quad(*(points[i] for i in corners),color)

    def loft(self, rings, color, sides=14, stripe=None):
        """Rings are (x,y,z,radius_x,radius_z). Use elliptical cross sections."""
        rows=[]
        for x,y,z,rx,rz in rings:
            rows.append([(x+rx*math.sin(i*math.tau/sides), y,
                          z+rz*math.cos(i*math.tau/sides)) for i in range(sides)])
        for k,(a,b) in enumerate(zip(rows,rows[1:])):
            for i in range(sides):
                j=(i+1)%sides
                self.quad(a[i],a[j],b[j],b[i],stripe(i,k) if stripe else color)
        for row, reverse in [(rows[0],True),(rows[-1],False)]:
            for i in range(1,sides-1):
                if reverse: self.triangle(row[0],row[i+1],row[i],color)
                else: self.triangle(row[0],row[i],row[i+1],color)

    def oval(self, center, radii, color, sides=14, bands=8):
        x,y,z=center
        rings=[]
        for i in range(bands+1):
            angle=(i/bands-.5)*math.pi
            r=max(.008, math.cos(angle))
            rings.append((x,y+math.sin(angle)*radii[1],z,r*radii[0],r*radii[2]))
        self.loft(rings,color,sides)

    def rod(self, a, b, radius, color, end=None, sides=8):
        axis=norm(sub(b,a))
        ref=(1,0,0) if abs(axis[0])<.88 else (0,0,1)
        u=norm(cross(axis,ref)); v=cross(axis,u)
        rings=[]
        for p,r in ((a,radius),(b,radius if end is None else end)):
            rings.append([tuple(p[k]+r*(u[k]*math.cos(i*math.tau/sides)+v[k]*math.sin(i*math.tau/sides))
                                for k in range(3)) for i in range(sides)])
        for i in range(sides):
            j=(i+1)%sides
            self.quad(rings[0][i],rings[0][j],rings[1][j],rings[1][i],color)
        for k,r in enumerate(rings):
            for i in range(1,sides-1):
                self.triangle(r[0],r[i],r[i+1],color)


def glb(objects, target):
    """Each named object uses vertex colours and shares one opaque material."""
    binary=bytearray()
    j={'asset':{'version':'2.0','generator':'Einhenhar Saga'},'scene':0,'scenes':[{'nodes':[]}],
       'nodes':[],'meshes':[],'accessors':[],'bufferViews':[],'materials':[{
       'name':'Pigmentos do porto','doubleSided':True,'pbrMetallicRoughness':{'metallicFactor':0,'roughnessFactor':1}}]}
    def attr(buf,component,count,kind,low=None,high=None,normalized=False):
        while len(binary)%4: binary.append(0)
        view=len(j['bufferViews']); j['bufferViews'].append({'buffer':0,'byteOffset':len(binary),'byteLength':len(buf),'target':34962})
        binary.extend(buf)
        a={'bufferView':view,'componentType':component,'count':count,'type':kind}
        if low is not None: a.update(min=low,max=high)
        if normalized:a['normalized']=True
        j['accessors'].append(a);return len(j['accessors'])-1
    for name,mesh in objects.items():
        pos=bytearray(); nrm=bytearray(); colors=bytearray()
        lo=[float('inf')]*3; hi=[-float('inf')]*3
        for a,b,c,col in mesh.faces:
            normal=norm(cross(sub(b,a),sub(c,a)))
            lin=tuple(round(((v/255/12.92) if v<11 else ((v/255+.055)/1.055)**2.4)*255) for v in rgb(col))
            for p in (a,b,c):
                pos.extend(struct.pack('<3f',*p));nrm.extend(struct.pack('<3f',*normal));colors.extend((*lin,255))
                for k in range(3):lo[k]=min(lo[k],p[k]);hi[k]=max(hi[k],p[k])
        if not pos:continue
        count=len(pos)//12
        attributes={'POSITION':attr(pos,5126,count,'VEC3',lo,hi),'NORMAL':attr(nrm,5126,count,'VEC3'),
                    'COLOR_0':attr(colors,5121,count,'VEC4',normalized=True)}
        idx=len(j['meshes']);j['meshes'].append({'name':name,'primitives':[{'attributes':attributes,'material':0}]})
        j['scenes'][0]['nodes'].append(len(j['nodes']));j['nodes'].append({'name':name,'mesh':idx})
    while len(binary)%4:binary.append(0)
    j['buffers']=[{'byteLength':len(binary)}];data=json.dumps(j,separators=(',',':')).encode()
    data+=b' '*(-len(data)%4)
    Path(target).write_bytes(struct.pack('<4sIIII',b'glTF',2,28+len(data)+len(binary),len(data),0x4e4f534a)+data+struct.pack('<II',len(binary),0x004e4942)+binary)
