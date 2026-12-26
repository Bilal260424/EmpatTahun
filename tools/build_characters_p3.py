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
    ('EyeWhite',(.76,.72,.63),.47),('Iris',(.032,.020,.015),.5),('Lips',(.31,.11,.082),.85),('ShirtTrim',(.22,.22,.19),.86),('Metal',(.55,.37,.12),.5),('Accent',(.8,.72,.52),.83),('DarkTrim',(.06,.09,.1),.83),('Plaid1',(.32,.07,.05),.88),('Plaid2',(.54,.30,.22),.88),('Plaid3',(.12,.14,.16),.88),('Plaid4',(.71,.58,.48),.88),('Apron',(.32,.19,.08),.82)]}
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

# Mesh groups follow the existing articulated pivot system. All garments are
# separate low-poly meshes, not merely changes of shirt color.
OUTFITS=['tee','flannel','workshirt','tank','hoodie','blazer','blouse','apron','cardigan']
def group(kind,key,parent):
    return empty(kind+'_'+key+'_'+parent.name,(0,0,0),parent)

def garment(name,parent,levels,material='Shirt',seg=16,plaid=False):
    o=ring(name,parent,levels,material,seg)
    if plaid:
        for k in ['Plaid1','Plaid2','Plaid3','Plaid4']:o.data.materials.append(M[k])
        for j,p in enumerate(o.data.polygons):
            row=j//seg;col=j%seg
            p.material_index=[1,2,3,4][((row//2)%2)*2+(col//2)%2] if j<(len(levels)-1)*seg else 2
    return o

def torso_clothes(trunk,hip,sh,shoulder,waist,hipw):
    for key in OUTFITS:
        g=group('Outfit',key,trunk)
        w=1.07 if key in ['hoodie','flannel','blazer','cardigan'] else (0.95 if key=='tank' else 1)
        bottom=hip-(.075 if key in ['blazer','cardigan','flannel'] else .024)
        top=shoulder*(.80 if key=='tank' else .98)
        levels=[]
        # Eight vertical courses allow a woven color-block flannel.
        for i in range(11):
            t=i/10
            if t<.35:rx=(hipw+.025)*(1-t/.35)+(waist+.018)*(t/.35)
            elif t<.8:rx=(waist+.018)*(1-(t-.35)/.45)+(top+.006)*((t-.35)/.45)
            else:rx=(top+.006)*(1-(t-.8)/.2)+(.105)*((t-.8)/.2)
            ry=.12-.026*math.sin(t*math.pi)
            levels.append((bottom+(sh+.045-bottom)*t,rx*w,ry*w,0))
        if key=='tank':
            levels[-2]=(sh+.012,.096,.075,0)
            levels[-1]=(sh+.04,.074,.067,0)
        garment('Fabric',g,levels,'Shirt',20,plaid=key=='flannel')
        if key in ['flannel','workshirt','blazer','blouse','cardigan']:
            # Placket, collar points and buttons distinguish the silhouettes.
            cube('Placket',g,(0,.133,hip+.19),(.029,.014,.43),'DarkTrim',.003)
            for i in range(4):
                ell('Button'+str(i),g,(0,.143,hip+.065+i*.105),(.012,.008,.012),'Accent',8,5)
            for side in [-1,1]:
                collar=cube('CollarPoint',g,(side*.058,.12,sh-.015),(.073,.024,.113),'ShirtTrim',.006)
                collar.rotation_euler[1]=side*.37
        else:
            ell('NeckTrim',g,(0,.01,sh+.036),(.098,.084,.023),'ShirtTrim')
        if key in ['workshirt','flannel']:
            for side in [-1,1]:
                cube('Pocket',g,(side*.088,.126,sh-.155),(.079,.018,.094),'ShirtTrim',.008)
                cube('PocketFlap',g,(side*.088,.138,sh-.114),(.082,.018,.023),'DarkTrim',.005)
        if key=='blazer':
            for side in [-1,1]:
                p=cube('Lapel',g,(side*.061,.138,sh-.139),(.07,.025,.22),'DarkTrim',.01)
                p.rotation_euler[1]=side*.22
        if key=='blouse':
            ell('BowL',g,(-.028,.142,sh-.04),(.037,.019,.026),'Accent',12,7)
            ell('BowR',g,(.028,.142,sh-.04),(.037,.019,.026),'Accent',12,7)
        if key=='hoodie':
            ell('Hood',g,(0,-.09,sh+.04),(.135,.088,.126),'ShirtTrim',16,9)
            cube('KangarooPocket',g,(0,.129,hip+.08),(.235,.022,.118),'ShirtTrim',.014)
            for side in [-1,1]:cube('Drawstring',g,(side*.036,.142,sh-.13),(.011,.009,.16),'Accent',.003)
        if key=='apron':
            cube('Bib',g,(0,.142,sh-.25),(.245,.026,.30),'Apron',.020)
            cube('ApronHem',g,(0,.145,hip-.01),(.31,.03,.225),'Apron',.012)
            for side in [-1,1]:cube('ApronStrap',g,(side*.081,.132,sh-.075),(.03,.018,.18),'Apron',.005)
            cube('ApronPocket',g,(.045,.163,hip+.06),(.115,.016,.084),'DarkTrim',.009)

def sleeves(arm,fore,tag):
    for key in OUTFITS:
        if key=='tank':continue
        g=group('Outfit',key,arm)
        long=key in ['flannel','hoodie','blazer','cardigan']
        length=.232 if long else (.15 if key=='blouse' else .17)
        radius=.071 if key in ['hoodie','blazer'] else .064
        garment('UpperSleeve',g,[(-length,radius*.84,radius*.91,0),(-length*.8,radius,radius,0),(-.07,radius,radius,0),(.02,radius*.96,radius*.9,0),(.05,.036,.039,0)],'Shirt',16,key=='flannel')
        if long:
            f=group('Outfit',key,fore)
            garment('LowerSleeve',f,[(-.214,.046,.048,0),(-.17,.051,.053,0),(-.09,.056,.055,0),(0,.061,.062,0)],'Shirt',16,key=='flannel')
            ring('Cuff',f,[(-.22,.045,.049,0),(-.18,.048,.052,0)],'ShirtTrim',14)
        else:ring('SleeveHem',g,[(-length,.054,.059,0),(-length+.021,.057,.061,0)],'ShirtTrim',14)

def make(gender,hero=False):
    female=gender=='female'
    root=empty('CharacterRoot',(0,0,0))
    hip=.86 if female else .90
    sh=1.37 if female else 1.43
    shoulder=.175 if female else .205
    waist=.127 if female else .148
    hipw=.168 if female else .160
    if hero:shoulder=.183;waist=.126;hipw=.176
    trunk=empty('TorsoPivot',(0,0,0),root)
    # Neutral underlying skin, explicitly concealed by clothing.
    ring('BodyBase',trunk,[(hip-.02,hipw-.018,.093,0),(hip+.16,waist-.015,.079,0),(sh-.035,shoulder-.028,.084,0),(sh+.04,.075,.058,0)],'Skin',16)
    torso_clothes(trunk,hip,sh,shoulder,waist,hipw)
    ring('HipPants',root,[(hip-.09,hipw-.014,.094,0),(hip-.025,hipw+.008,.101,0),(hip+.018,hipw+.004,.102,0)],'Pants',16)
    ring('Neck',root,[(sh+.01,.058,.062,0),(sh+.105,.056,.055,.004)],'Skin')
    for side,tag in [(-1,'L'),(1,'R')]:
        arm=empty('PivotArm'+tag,(side*(shoulder-.019),0,sh-.045),root)
        fore=empty('PivotForearm'+tag,(0,0,-.225),arm)
        ring('UpperArmSkin'+tag,arm,[(-.235,.043,.043,0),(-.15,.047,.050,0),(-.05,.054,.055,0),(.035,.040,.042,0)],'Skin',14)
        ring('Forearm'+tag,fore,[(-.213,.032,.034,0),(-.10,.039,.041,0),(0,.042,.044,0)],'Skin',14)
        ell('Hand'+tag,fore,(0,0,-.25),(.043,.030,.067),'Skin',14,8)
        ell('Thumb'+tag,fore,(-side*.03,.013,-.23),(.017,.019,.035),'Skin',10,6)
        sleeves(arm,fore,tag)
        if tag=='L':
            watch=group('Acc','watch',fore)
            ring('WatchBand',watch,[(-.207,.040,.045,0),(-.174,.042,.045,0)],'DarkTrim',12)
            cube('WatchFace',watch,(0,.05,-.19),(.04,.017,.045),'Metal',.006)
        leg=empty('PivotThigh'+tag,(side*.087,0,hip-.073),root)
        length=hip-.073-.445
        ring('TrouserThigh'+tag,leg,[(-length-.025,.065,.070,0),(-length*.45,.079,.081,0),(0,.086,.094,0)],'Pants',14)
        shin=empty('PivotShin'+tag,(0,0,-length),leg)
        ring('TrouserHem'+tag,shin,[(-.36,.049,.055,0),(-.19,.060,.068,0),(.022,.064,.067,0)],'Pants',14)
        cube('SneakerToe'+tag,shin,(0,.041,-.386),(.123,.22,.100),'Shoe',.029)
        cube('Sole'+tag,shin,(0,.042,-.435),(.131,.228,.034),'Sole',.015)
        for j in range(3):cube('Lace'+str(j),shin,(0,.060+j*.025,-.333-j*.009),(.06,.012,.008),'Sole',.003)
    hp=empty('HeadPivot',(0,0,sh+.065),root)
    # Rounded stylized skull and deliberately softer jaw for the owner.
    headw=1.06 if hero else 1.0
    # Continuous facial surface: integrated bridge, cheeks, eye sockets and jaw.
    # Coordinates face +Y, matching the existing articulated head pivot.
    levels=[(.011,.050,.063,.012),(.035,.073,.078,.013),(.066,.090,.091,.015),(.100,.103,.096,.012),(.133,.115,.100,.010),(.165,.119,.104,.006),(.195,.120,.107,.003),(.220,.119,.108,.001),(.250,.115,.106,-.003),(.284,.107,.101,-.006),(.315,.088,.089,-.006),(.335,.067,.077,-.006),(.350,.038,.047,-.005),(.357,.014,.018,-.005)]
    verts=[];faces=[];seg=64
    def gauss(x,c,w):return math.exp(-((x-c)/w)**2)
    for z,rx,ry,cy in levels:
        for i in range(seg):
            t=2*math.pi*i/seg
            x=math.cos(t)*rx*headw
            y=cy+math.sin(t)*ry
            front=max(0,math.sin(t))**6
            nose=.025*gauss(x,0,.027)*gauss(z,.15,.047)
            cheek=.008*(gauss(x,.067,.035)+gauss(x,-.067,.035))*gauss(z,.145,.04)
            socket=.007*(gauss(x,.050,.029)+gauss(x,-.050,.029))*gauss(z,.194,.023)
            y+=front*(nose+cheek-socket)
            verts.append((x,y,z))
    for j in range(len(levels)-1):
        for i in range(seg):
            a=j*seg+i;b=j*seg+(i+1)%seg
            faces.append((a,b,b+seg,a+seg))
    faces.append(tuple(reversed(range(seg))))
    faces.append(tuple((len(levels)-1)*seg+i for i in range(seg)))
    mesh=bpy.data.meshes.new('FacialSurface');mesh.from_pydata(verts,[],faces);mesh.update()
    obj=bpy.data.objects.new('HeadSkin',mesh);bpy.context.collection.objects.link(obj)
    assign(obj,'Skin',hp,(0,0,0))
    for side,tag in [(-1,'L'),(1,'R')]:
        ell('Ear'+tag,hp,(side*.119*headw,.002,.151),(.024,.022,.04),'Skin',12,8)
        ell('Eye'+tag,hp,(side*.050*headw,.100,.19),(.032,.015,.019),'EyeWhite',14,8)
        ell('Iris'+tag,hp,(side*.050*headw,.113,.19),(.013,.006,.015),'Iris',12,8)
        brow=ell('Brow'+tag,hp,(side*.054*headw,.105,.229),(.035,.009,.008),'Hair',12,6)
        brow.rotation_euler[1]=side*(.15 if hero else .07)
    ell('NoseBridge',hp,(0,.102,.155),(.017,.028,.038),'Skin',12,8)
    ell('NoseTip',hp,(0,.122,.137),(.024,.024,.019),'Skin',12,8)
    ell('Mouth',hp,(0,.108,.091),(.032,.008,.007),'Lips',16,6)
    # Visually distinct headwear/silhouettes.
    short=empty('HairShort',(0,0,0),hp)
    ell('ShortBase',short,(0,-.022,.291),(.121*headw,.115,.084),'Hair',18,10)
    for i in range(3):
        q=ell('SidePart',short,(-.065+i*.049,.037,.308+i*.009),(.073,.075,.041),'Hair',15,8);q.rotation_euler[1]=-.25
    wave=empty('HairWave',(0,0,0),hp)
    ell('WaveBase',wave,(0,-.015,.29),(.13*headw,.117,.093),'Hair',18,10)
    for i in range(4):
        q=ell('Sweep',wave,(-.09+i*.052,.055,.31+math.sin(i)*.024),(.052,.072,.051),'Hair',14,8);q.rotation_euler[1]=-.18
    long=empty('HairLong',(0,0,0),hp)
    ell('LongBase',long,(0,-.021,.29),(.131*headw,.11,.094),'Hair',18,10)
    ell('LongLength',long,(0,-.088,.055),(.145*headw,.065,.25),'Hair',18,10)
    for side in [-1,1]:
        q=ell('LongFaceFrame',long,(side*.115,.015,.08),(.039,.048,.193),'Hair',14,8);q.rotation_euler[1]=side*.15
    bun=empty('HairBun',(0,0,0),hp)
    ell('SweptCrown',bun,(0,-.017,.293),(.131*headw,.116,.088),'Hair',18,10)
    ell('Bun',bun,(0,-.105,.34),(.073,.078,.072),'Hair',16,9)
    for side in [-1,1]:
        q=ell('SideSweep',bun,(side*.085,.04,.294),(.06,.071,.037),'Hair',14,8);q.rotation_euler[1]=side*.25
    hijab=empty('HairHijab',(0,0,0),hp)
    ell('CoveredCrown',hijab,(0,-.016,.276),(.139,.127,.112),'Hair',18,10)
    ell('CoveredBack',hijab,(0,-.070,.061),(.15,.091,.22),'Hair',18,10)
    for side in [-1,1]:ell('Drape',hijab,(side*.104,.035,.06),(.042,.07,.13),'Hair',14,8)
    cap=empty('HairCap',(0,0,0),hp)
    ell('CapCrown',cap,(0,-.012,.293),(.132,.116,.081),'Hair',18,10)
    cube('CapVisor',cap,(0,.123,.268),(.235,.151,.026),'DarkTrim',.012)
    glasses=group('Acc','glasses',hp)
    for side in [-1,1]:
        for z in [.167,.213]:cube('GlassesHorizontal',glasses,(side*.05,.127,z),(.078,.010,.009),'DarkTrim',.004)
        for x in [side*.05-.039,side*.05+.039]:cube('GlassesVertical',glasses,(x,.127,.19),(.010,.010,.055),'DarkTrim',.004)
    cube('Bridge',glasses,(0,.135,.195),(.029,.010,.008),'Metal',.003)
    ear=group('Acc','earrings',hp)
    for side in [-1,1]:ell('GoldStud',ear,(side*.129,.013,.12),(.011,.012,.016),'Metal',10,6)
    beard=group('Acc','beard',hp)
    ell('ChinBeard',beard,(0,.078,.049),(.055,.034,.026),'Hair',12,7)
    for side in [-1,1]:ell('Moustache',beard,(side*.021,.111,.109),(.025,.009,.007),'Hair',12,6)
    bag=empty('Backpack',(0,0,0),root)
    cube('BackpackBody',bag,(0,-.15,sh-.245),(.295,.17,.37),'Bag',.045)
    cube('BackpackPocket',bag,(0,-.25,sh-.30),(.22,.05,.16),'BagTrim',.025)
    for side in [-1,1]:
        q=cube('Strap',bag,(side*.113,.115,sh-.135),(.028,.016,.285),'BagTrim',.009);q.rotation_euler[1]=side*.13
        cube('StrapTop',bag,(side*.113,0,sh+.022),(.03,.22,.024),'BagTrim',.008)
    cross=group('Acc','satchel',trunk)
    q=cube('CrossStrap',cross,(0,.14,hip+.27),(.028,.013,.53),'BagTrim',.005);q.rotation_euler[1]=-.47
    cube('CrossBag',cross,(.17,.055,hip+.01),(.19,.12,.18),'Bag',.023)
    cube('CrossBagFlap',cross,(.17,.119,hip+.05),(.19,.026,.11),'BagTrim',.012)
    return root

def descend(o):return [o]+[x for child in o.children for x in descend(child)]
def export(root,name):
    bpy.ops.object.select_all(action="DESELECT")
    for o in descend(root):o.select_set(True)
    bpy.context.view_layer.objects.active=root
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT,name+'.glb'),export_format='GLB',use_selection=True,export_yup=True,export_materials='EXPORT')
def preset(root,outfit,hair,accessories,shirt,pants,skin):
    for o in descend(root):
        name=o.name
        if o.type=='EMPTY':
            enabled=True
            if name.startswith('Outfit_'):enabled=name.split('_')[1]==outfit
            if name.startswith('Acc_'):enabled=name.split('_')[1] in accessories
            if any(name.startswith('Hair'+h) for h in ['Short','Wave','Long','Bun','Hijab','Cap']):enabled=name.startswith('Hair'+hair)
            if name.startswith('Backpack'):enabled='backpack' in accessories
            if not enabled:
                for node in descend(o):node.hide_render=True
        if o.type=='MESH':
            for i,m in enumerate(o.data.materials):
                cat=m.name
                c={'Shirt':shirt,'ShirtTrim':tuple(v*.65 for v in shirt),'Skin':skin,'Pants':pants}.get(cat)
                if c:
                    key=root.name+cat
                    nm=bpy.data.materials.get(key) or mat(key,c)
                    o.data.materials[i]=nm

male=make('male');export(male,'male_p3')
female=make('female');export(female,'female_p3')
hero=make('female',True);export(hero,'chaca_p3')
# Retain reproducible design source, produce an actual asset showcase.
male.location=(-.85,0,0);hero.location=(0,0,0);female.location=(.85,0,0)
preset(male,'flannel','Wave',['backpack','watch'],(.32,.15,.09),(.09,.13,.16),(.56,.32,.18))
preset(hero,'blouse','Bun',['earrings','satchel','watch'],(.83,.58,.23),(.18,.10,.07),(.69,.40,.25))
preset(female,'cardigan','Hijab',['glasses','satchel'],(.38,.52,.40),(.13,.15,.16),(.55,.29,.17))
ground=mat('Backdrop',(.26,.28,.27),.92)
bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.006));bpy.context.object.data.materials.append(ground)
def light(name,at,energy,size,color):
    bpy.ops.object.light_add(type='AREA',location=at);o=bpy.context.object;o.name=name;o.data.energy=energy;o.data.shape='DISK';o.data.size=size;o.data.color=color;o.rotation_euler=(Vector((0,0,1))-o.location).to_track_quat('-Z','Y').to_euler()
light('Key',(2,4,5),550,5,(1,.91,.76));light('Fill',(-3,2,3),330,4,(.74,.83,1));light('Rim',(1,-3,4),420,3,(1,.82,.55))
bpy.ops.object.camera_add(location=(.2,6,2.3));cam=bpy.context.object;cam.rotation_euler=(Vector((0,0,1.0))-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.type='ORTHO';cam.data.ortho_scale=3.2
s=bpy.context.scene;s.camera=cam;s.render.engine='CYCLES';s.cycles.samples=20;s.cycles.use_denoising=False;s.render.resolution_x=1400;s.render.resolution_y=920;s.render.resolution_percentage=80
s.world.color=(.22,.23,.23);s.render.image_settings.file_format='PNG'
ART=os.path.abspath(os.path.join(OUT,'..','..','art_source'));os.makedirs(ART,exist_ok=True)
s.render.filepath=os.path.join(ART,'p3_character_lineup.png')
# Save editable Blender source without duplicate old project file.
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ART,'p3_character_lineup.blend'),compress=True)
bpy.ops.render.render(write_still=True)
