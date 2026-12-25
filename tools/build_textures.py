"""Generate original reusable tileable surface color textures, using deterministic noise."""
from PIL import Image,ImageFilter,ImageDraw
import numpy as np, os
n=512; rng=np.random.default_rng(20261225)
out=os.path.join(os.path.dirname(__file__),'..','assets','textures');os.makedirs(out,exist_ok=True)
def noise(scale):
    a=rng.integers(0,256,(scale,scale),dtype=np.uint8)
    return np.asarray(Image.fromarray(a).resize((n,n),Image.Resampling.BICUBIC),dtype=float)/255-.5
def field(base,amps):
    a=np.zeros((n,n),float)
    for sc,amp in amps:a+=noise(sc)*amp
    pix=np.clip(np.array(base)[None,None,:]+a[:,:,None],0,255).astype(np.uint8)
    return Image.fromarray(pix,'RGB')
road=field([125,124,118],[(9,22),(40,17),(256,32),(512,24)])
d=ImageDraw.Draw(road)
for _ in range(1800):
    x,y=int(rng.integers(n)),int(rng.integers(n));v=int(rng.integers(80,158));d.point((x,y),fill=(v,v,v-2))
road.save(os.path.join(out,'asphalt.png'))
wall=field([217,212,195],[(5,18),(18,12),(100,8),(512,12)])
d=ImageDraw.Draw(wall)
for _ in range(30):
    x,y=int(rng.integers(n)),int(rng.integers(n));v=int(rng.integers(165,202));d.line([(x,y),(x+int(rng.integers(-10,10)),min(y+int(rng.integers(10,49)),n))],fill=(v,v-2,v-9),width=1)
wall.save(os.path.join(out,'plaster.png'))
brick=field([177,142,103],[(8,12),(48,17),(512,16)])
d=ImageDraw.Draw(brick)
for r in range(8):
    y=r*64
    d.line((0,y,n,y),fill=(115,108,95),width=4)
    for x in range(-64+(r%2)*64,n,128):
        d.line((x,y,x,y+64),fill=(115,108,95),width=4)
brick.save(os.path.join(out,'brick.png'))
paver=field([169,162,149],[(16,15),(100,19),(512,18)])
d=ImageDraw.Draw(paver)
for y in range(0,n,64):
    d.line((0,y,n,y),fill=(101,103,96),width=3)
    for x in range(-64+((y//64)%2)*32,n,64):d.line((x,y,x,y+64),fill=(110,112,103),width=3)
paver.save(os.path.join(out,'paver.png'))
tile=field([209,207,192],[(8,8),(96,7),(512,9)])
d=ImageDraw.Draw(tile)
for x in range(0,n,128):d.line((x,0,x,n),fill=(150,149,139),width=3)
for y in range(0,n,128):d.line((0,y,n,y),fill=(150,149,139),width=3)
tile.save(os.path.join(out,'tile.png'))
roof=field([152,100,75],[(8,13),(50,13),(512,14)])
d=ImageDraw.Draw(roof)
for y in range(0,n,64):
    d.line((0,y,n,y),fill=(97,65,50),width=5)
    for x in range(-42+(y//64%2)*42,n,84):
        d.arc((x-3,y-12,x+82,y+62),0,180,fill=(114,75,56),width=3)
roof.save(os.path.join(out,'roof.png'))
metal=field([157,169,162],[(5,16),(96,5),(512,5)])
d=ImageDraw.Draw(metal)
for x in range(0,n,32):
    d.line((x,0,x,n),fill=(103,120,113),width=5)
    d.line((x+7,0,x+7,n),fill=(186,195,185),width=4)
metal.save(os.path.join(out,'metal.png'))
wood=field([168,132,95],[(7,10),(45,12),(512,9)])
d=ImageDraw.Draw(wood)
for y in range(4,n,15):
    d.line([(0,y),(n//3,y+int(rng.integers(-4,4))),(n,y)],fill=(130,96,67),width=1)
wood.save(os.path.join(out,'wood.png'))
# Subtle, tileable normal maps derived from the procedural relief.
for name in ('asphalt','plaster','paver','tile','roof','metal','wood','brick'):
    src=Image.open(os.path.join(out,name+'.png')).convert('L').filter(ImageFilter.GaussianBlur(.75))
    h=np.asarray(src,dtype=float)/255
    dx=(np.roll(h,1,axis=1)-np.roll(h,-1,axis=1))*2.5
    dy=(np.roll(h,1,axis=0)-np.roll(h,-1,axis=0))*2.5
    normal=np.stack([dx,dy,np.ones_like(dx)],axis=-1)
    normal/=np.linalg.norm(normal,axis=-1,keepdims=True)
    Image.fromarray(np.uint8(np.clip((normal*.5+.5)*255,0,255))).save(os.path.join(out,name+'_normal.png'))
