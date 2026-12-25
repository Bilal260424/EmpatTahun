"""Original modular stylized character mesh generator. Blender Python 4.x."""
import bpy, math, os, sys
from mathutils import Vector
OUT=os.path.abspath(os.path.join(os.path.dirname(__file__),'..','assets','characters'))
os.makedirs(OUT,exist_ok=True)
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
for m in list(bpy.data.materials): bpy.data.materials.remove(m)
def mat(n,c,rough=.8):
    m=bpy.data.materials.new(n); m.diffuse_color=(*c,1); m.use_nodes=True
    b=m.node_tree.nodes.get('Principled BSDF'); b.inputs['Base Color'].default_value=(*c,1); b.inputs['Roughness'].default_value=rough
    return m
M={k:mat(k,c,r) for k,c,r in [
    ('Skin',(.53,.29,.175),.72),('Hair',(.045,.032,.028),.81),('Shirt',(.14,.29,.27),.88),('Pants',(.10,.14,.18),.88),
    ('Shoe',(.08,.075,.068),.76),('Sole',(.58,.53,.45),.84),('Bag',(.40,.23,.115),.87),('BagTrim',(.11,.135,.12),.82),
    ('EyeWhite',(.76,.72,.63),.47),('Iris',(.032,.020,.015),.5),('Lips',(.31,.11,.082),.85),('ShirtTrim',(.22,.22,.19),.86)]}
def empty(name,where,parent=None):
    o=bpy.data.objects.new(name,None); bpy.context.collection.objects.link(o); o.parent=parent; o.location=where; return o
def assign(o,material,parent,local):
    o.parent=parent; o.location=local; o.data.materials.append(M[material])
    for p in o.data.polygons: p.use_smooth=True
    return o
def ell(name,parent,center,scale,material,segments=16,rings=10):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segments,ring_count=rings,radius=1,location=(0,0,0))
    o=bpy.context.object;o.name=name;o.scale=scale; bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    return assign(o,material,parent,center)
def ring(name,parent,levels,material,seg=16):
    verts=[]; faces=[]
    # Each level: z,x radius,y radius, center_y
    for z,rx,ry,cy in levels:
        for i in range(seg):
            a=2*math.pi*i/seg;verts.append((math.cos(a)*rx,cy+math.sin(a)*ry,z))
    for j in range(len(levels)-1):
        for i in range(seg):
            a=j*seg+i; b=j*seg+(i+1)%seg; faces.append((a,b,b+seg,a+seg))
    faces.append(tuple(reversed(range(seg)))); faces.append(tuple((len(levels)-1)*seg+i for i in range(seg)))
    mesh=bpy.data.meshes.new(name+'Mesh');mesh.from_pydata(verts,[],faces);mesh.update()
    o=bpy.data.objects.new(name,mesh);bpy.context.collection.objects.link(o);return assign(o,material,parent,(0,0,0))
def cube(name,parent,center,scale,material,bevel=.012):
    bpy.ops.mesh.primitive_cube_add(size=1,location=(0,0,0));o=bpy.context.object;o.name=name;o.scale=scale;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    b=o.modifiers.new('Soft edges','BEVEL'); b.width=bevel;b.segments=2
    o.modifiers.new('Normals','WEIGHTED_NORMAL')
    bpy.context.view_layer.objects.active=o
    for mod in list(o.modifiers): bpy.ops.object.modifier_apply(modifier=mod.name)
    return assign(o,material,parent,center)
def make(gender):
    female=gender=='female'
    root=empty('CharacterRoot',(0,0,0))
    h=1.68 if female else 1.78
    hip=.88 if female else .92; sh=1.36 if female else 1.44
    shoulder=.18 if female else .215; waist=.135 if female else .151; hipw=.172 if female else .161
    trunk=empty('TorsoPivot',(0,0,0),root)
    ring('ShirtBody',trunk,[(hip-.025,hipw+.025,.132,0),(hip+.065,waist+.022,.118,0),(hip+.16,waist,.095,0),(sh-.10,shoulder-.035,.115,.012),(sh-.015,shoulder,.103,.002),(sh+.055,.10,.082,0)],'Shirt',20)
    ring('HipPants',root,[(hip-.108,hipw-.018,.095,0),(hip-.035,hipw-.002,.105,0),(hip+.018,hipw-.014,.102,0)],'Pants',18)
    ring('Neck',root,[(sh+.01,.067,.063,0),(sh+.12,.059,.058,.004)],'Skin')
    ell('Collar',trunk,(0,.0,sh+.025),(.105,.085,.021),'ShirtTrim')
    # Shirt pocket and seam, front +Y.
    cube('ChestPocket',trunk,(-.092,.103,sh-.14),(.067,.012,.070),'ShirtTrim',.008)
    cube('PocketStitch',trunk,(-.092,.111,sh-.108),(.055,.007,.008),'Shirt',.002)
    for side,tag in [(-1,'L'),(1,'R')]:
        arm=empty('PivotArm'+tag,(side*(shoulder-.027),0,sh-.045),root)
        ring('Sleeve'+tag,arm,[(-.19,.054,.058,0),(-.08,.061,.061,0),(.03,.058,.057,0),(.055,.033,.034,0)],'Shirt')
        fore=empty('PivotForearm'+tag,(0,0,-.225),arm)
        ring('UpperArmSkin'+tag,arm,[(-.24,.043,.045,0),(-.15,.053,.053,0)],'Skin')
        ring('Forearm'+tag,fore,[(-.21,.033,.037,0),(-.12,.041,.043,0),(0,.044,.044,0)],'Skin')
        ell('Hand'+tag,fore,(0,0,-.25),(.043,.038,.071),'Skin',12,8)
        ell('Thumb'+tag,fore,(-side*.034,.015,-.23),(.018,.019,.038),'Skin',10,6)
        leg=empty('PivotThigh'+tag,(side*.091,0,hip-.075),root)
        thigh_len=(hip-.075-.45)
        ring('TrouserThigh'+tag,leg,[(-thigh_len-.018,.066,.070,0),(-thigh_len*.45,.078,.083,0),(0,.088,.092,0)],'Pants')
        shin=empty('PivotShin'+tag,(0,0,-thigh_len),leg)
        ring('TaperedTrouser'+tag,shin,[(-.36,.049,.059,0),(-.18,.062,.067,0),(.030,.054,.058,0)],'Pants')
        ell('Sneaker'+tag,shin,(0,.047,-.385),(.061,.132,.058),'Shoe',16,8)
        cube('RubberSole'+tag,shin,(0,.046,-.43),(.108,.217,.021),'Sole',.009)
        for k in range(3): cube('Lace'+tag+str(k),shin,(0,.046+k*.025,-.337-k*.004),(.059,.009,.006),'Sole',.002)
    # Head: narrow jaw, cheekbones, subtle eyes.
    hp=empty('HeadPivot',(0,0,sh+.065),root)
    ring('HeadSkin',hp,[(.02,.053,.063,.006),(.07,.093,.081,.015),(.14,.115,.093,.012),(.22,.116,.103,.003),(.29,.105,.092,-.005),(.335,.067,.068,-.004),(.351,.020,.022,-.005)],'Skin',28)
    for side,tag in [(-1,'L'),(1,'R')]:
        ell('Ear'+tag,hp,(side*.111,.003,.157),(.024,.019,.042),'Skin',12,8)
        ell('Eye'+tag,hp,(side*.049,.094,.192),(.029,.012,.015),'EyeWhite',16,8)
        ell('Iris'+tag,hp,(side*.049,.104,.192),(.012,.005,.012),'Iris',12,8)
        brow=ell('Brow'+tag,hp,(side*.051,.096,.225),(.032,.008,.007),'Hair',12,6)
        brow.rotation_euler[1]=side*.12
    ell('NoseBridge',hp,(0,.094,.157),(.019,.030,.047),'Skin',12,8)
    ell('NoseTip',hp,(0,.115,.139),(.024,.021,.020),'Skin',12,8)
    ell('Mouth',hp,(0,.095,.091),(.034,.006,.007),'Lips',16,6)
    # Hair cap styles; choose via runtime group visibility.
    hairshort=empty('HairShort',(0,0,0),hp)
    ell('ShortHairCap',hairshort,(0,-.011,.287),(.122,.111,.092),'Hair',18,10)
    for i in range(3):
        p=ell('ShortSweep'+str(i),hairshort,(-.063+i*.057,.037,.31+(.012 if i==1 else 0)),(.065,.080,.045),'Hair',16,10);p.rotation_euler[1]=-.13
    hairwave=empty('HairWave',(0,0,0),hp)
    ell('WaveCap',hairwave,(0,-.012,.291),(.13,.119,.098),'Hair',18,10)
    for i in range(5):
        ell('WaveTuft'+str(i),hairwave,(-.092+i*.046,.045,.318+math.sin(i)*.012),(.047,.06,.056),'Hair',14,8)
    hairlong=empty('HairLong',(0,0,0),hp)
    ell('LongCap',hairlong,(0,-.017,.284),(.126,.112,.093),'Hair',18,10)
    ell('LongBack',hairlong,(0,-.085,.105),(.137,.065,.22),'Hair',18,10)
    for side,tag in [(-1,'L'),(1,'R')]:
        lock=ell('SideLock'+tag,hairlong,(side*.102,.019,.11),(.04,.045,.15),'Hair',14,8);lock.rotation_euler[1]=side*.12
    bag=empty('Backpack',(0,0,0),root)
    cube('BackpackBody',bag,(0,-.145,sh-.23),(.29,.16,.37),'Bag',.04)
    cube('FrontPocket',bag,(0,-.236,sh-.29),(.23,.065,.16),'BagTrim',.025)
    for side in (-1,1):
        strap=cube('BagStrap'+str(side),bag,(side*.115,.105,sh-.13),(.028,.022,.29),'BagTrim',.010);strap.rotation_euler[1]=side*.14
        cube('BagTopStrap'+str(side),bag,(side*.115,0,sh+.016),(.029,.20,.022),'BagTrim',.01)
    return root
def descend(obj):
    return [obj]+[x for child in obj.children for x in descend(child)]
def export(root,gender):
    bpy.ops.object.select_all(action='DESELECT')
    for o in descend(root):o.select_set(True)
    bpy.context.view_layer.objects.active=root
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT,gender+'.glb'),export_format='GLB',use_selection=True,export_yup=True,export_materials='EXPORT')
def toggle(root,name,visible):
    for o in descend(root):
        if o.name.startswith(name):
            for q in descend(o):q.hide_render=not visible
male=make('male');export(male,'male')
female=make('female');export(female,'female')
# Original render of the actual mesh assets (no game screenshot).
male.location=(-.68,0,0);female.location=(.68,0,0)
toggle(male,'HairShort',True);toggle(male,'HairWave',False);toggle(male,'HairLong',False)
toggle(female,'HairShort',False);toggle(female,'HairWave',False);toggle(female,'HairLong',True)
for o in descend(female):
    if o.type=='MESH' and any(m.name=='Shirt' for m in o.data.materials):
        m=mat('FemalePreviewShirt',(.42,.19,.28),.88) if 'FemalePreviewShirt' not in bpy.data.materials else bpy.data.materials['FemalePreviewShirt']
        for i,x in enumerate(o.data.materials):
            if x.name=='Shirt':o.data.materials[i]=m
ground=mat('StudioFloor',(.12,.16,.16),.85)
bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.01));bpy.context.object.data.materials.append(ground)
def light(name,at,energy,size,color):
    bpy.ops.object.light_add(type='AREA',location=at);o=bpy.context.object;o.name=name;o.data.energy=energy;o.data.shape='DISK';o.data.size=size;o.data.color=color;o.rotation_euler=(Vector((0,0,1))-o.location).to_track_quat('-Z','Y').to_euler()
light('Key',(1.8,4,5),450,4,(1,.86,.72));light('Fill',(-3,2,3),250,3,(.72,.86,1));light('Rim',(0,-3,3.5),320,3,(1,.83,.65))
bpy.ops.object.camera_add(location=(2.1,5.6,2.45));cam=bpy.context.object;cam.rotation_euler=(Vector((0,0,.91))-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.type='ORTHO';cam.data.ortho_scale=3.15
s=bpy.context.scene;s.camera=cam;s.render.engine='CYCLES';s.cycles.samples=32;s.cycles.use_denoising=False;s.render.resolution_x=1200;s.render.resolution_y=900;s.render.resolution_percentage=70
s.world.color=(.17,.21,.20);s.render.image_settings.file_format='PNG'
ART=os.path.abspath(os.path.join(OUT,'..','..','art_source'));os.makedirs(ART,exist_ok=True)
s.render.filepath=os.path.join(ART,'character_study.png')
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ART,'character_study.blend'))
bpy.ops.render.render(write_still=True)
