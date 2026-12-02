"""Render ortográfico de malhas originais. Requer Pillow e compilador C."""
from ctypes import CDLL, c_int, c_void_p, c_float, c_ubyte
from pathlib import Path
import subprocess, tempfile, struct, sys
from PIL import Image
from malha import rgb

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
_build = tempfile.TemporaryDirectory()
_lib = Path(_build.name) / ('raster.dylib' if sys.platform == 'darwin' else 'raster.so')
subprocess.run(['cc', '-O3', '-shared', '-fPIC', str(HERE/'raster.c'), '-o', str(_lib), '-lm'],check=True)
_draw = CDLL(str(_lib)).raster
_draw.argtypes=[c_void_p,c_int,c_void_p,c_void_p,c_int,c_int]+[c_float]*8+[c_int]
def packed(mesh):
    return b''.join(struct.pack('<9f4B',*a,*b,*c,*rgb(col),255) for a,b,c,col in mesh.faces)
def render(data,size,view,pitch,scale,anchor,focus=(0,0,0),portrait=True):
    w,h=size
    out=(c_ubyte*(w*h*4))()
    depth=(c_float*(w*h))()
    for i in range(w*h):depth[i]=-10000
    _draw(data,len(data)//40,out,depth,w,h,view,pitch,scale,*anchor,*focus,int(portrait))
    return Image.frombytes('RGBA',size,bytes(out)),depth
