"""Render the harbor map using Kenney's CC0 city and pirate kit models.
Run with bpy-enabled Python. PREVIEW=1 renders a smaller inspection image.
"""
import bpy, os, math
from pathlib import Path
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)
scene = bpy.context.scene
scene.render.engine = 'CYCLES'
scene.cycles.device = 'CPU'
scene.render.threads_mode = 'FIXED'
scene.render.threads = 3
scene.cycles.samples = 16 if os.environ.get('PREVIEW') else 48
scene.cycles.use_denoising = True
scene.render.resolution_x = 640 if os.environ.get('PREVIEW') else 1280
scene.render.resolution_y = 360 if os.environ.get('PREVIEW') else 720
scene.render.resolution_percentage = 100
scene.view_settings.view_transform = 'AgX'
scene.view_settings.exposure = 0.4
scene.world.use_nodes = True
bg = scene.world.node_tree.nodes['Background']
bg.inputs['Color'].default_value = (0.13, 0.48, 0.58, 1)
bg.inputs['Strength'].default_value = 0.8

# Reuse imported model data, retaining each asset's original geometry/materials.
cache = {}
def model(pack, name, loc, scale=1, rot=0):
    key = (pack, name)
    if key not in cache:
        before = set(bpy.data.objects)
        bpy.ops.import_scene.gltf(filepath=str(ROOT/'packs'/pack/(name+'.glb')))
        objects = list(set(bpy.data.objects)-before)
        cache[key] = objects
    else:
        originals = cache[key]
        copies = {}
        for obj in originals:
            dup = obj.copy()
            scene.collection.objects.link(dup)
            copies[obj] = dup
        for obj, dup in copies.items():
            if obj.parent in copies:
                dup.parent = copies[obj.parent]
        objects = list(copies.values())
    for obj in objects:
        if obj.parent is None:
            obj.location = loc
            obj.scale = (scale,)*3
            obj.rotation_euler[2] = rot

# A continuous city surface with the shore along the front edge.
for x in range(-14, 15, 2):
    for y in range(0, 12, 2):
        # Two straight, legible streets and their intersection.
        if x == 0 and y == 2:
            n = 'road-crossroad'
        elif y == 2:
            n = 'road-straight'
        elif x == 0:
            n = 'road-straight'
        else:
            n = 'road-square'
        model('city-roads', n, (x, y, -0.12), 2, rot=(math.pi/2 if x == 0 and y != 2 else 0))

# Compact neighborhood framing a broad, mostly clear center.
buildings = [
 (-10,6,'city-commercial','building-a',1.75),(-7.6,7,'city-commercial','building-c',1.9),
 (-4.9,7.5,'city-commercial','building-f',1.9),(-2.2,7.7,'city-commercial','building-b',1.8),
 (0.8,7.5,'city-commercial','building-h',1.9),(3.7,7.5,'city-commercial','building-d',1.85),
 (6.4,7.2,'city-commercial','building-g',1.85),(9.2,6.8,'city-commercial','building-e',1.8),
 (-4,3.8,'city-suburban','building-type-a',1.2),(-1.7,4.0,'city-suburban','building-type-b',1.15),(1.7,4.0,'city-suburban','building-type-i',1.15),(4,3.8,'city-suburban','building-type-c',1.2),
 (-4.2,0,'city-suburban','building-type-d',1.05),(-2.4,0,'city-suburban','building-type-h',1.0),(2.4,0,'city-suburban','building-type-m',1.0),(4.2,0,'city-suburban','building-type-e',1.05),
 (-10,3.4,'city-suburban','building-type-a',1.5),(-7.9,3.7,'city-suburban','building-type-b',1.45),
 (-5.5,4.8,'city-suburban','building-type-d',1.4),(-3.1,5,'city-suburban','building-type-i',1.35),
 (2.8,4.9,'city-suburban','building-type-h',1.35),(5.2,4.6,'city-suburban','building-type-l',1.4),
 (7.8,3.9,'city-suburban','building-type-c',1.4),(10,3.2,'city-suburban','building-type-m',1.45),
 (-10,-0.1,'city-suburban','building-type-e',1.4),(-7.8,-0.2,'city-commercial','building-i',1.35),
 (7.9,-0.2,'city-commercial','building-j',1.35),(10,-0.2,'city-suburban','building-type-a',1.4),
 (-10,-1.2,'city-suburban','building-type-b',1.2),(-7.6,-1.2,'city-suburban','building-type-d',1.2),
 (7.6,-1.2,'city-suburban','building-type-l',1.2),(10,-1.2,'city-suburban','building-type-h',1.2)]
for x,y,p,n,s in buildings:
    model(p,n,(x,y,-0.05),s)
for x,y,s in [(-11,5,1.4),(-8.8,5.3,1.4),(-6.7,5.7,1.3),(-4,5.8,1.3),(-1.3,5.4,1.3),(1.5,5.4,1.3),(4,5.7,1.35),(6.8,5.6,1.4),(9,5.2,1.4),(11,4.8,1.4),(-6.6,2.8,1.2),(-4.4,3.5,1.15),(4.5,3.4,1.15),(6.6,2.8,1.2),(-6,-1.5,1.15),(6,-1.5,1.15)]:
    model('city-suburban','tree-large',(x,y,-0.04),s)
for x in [-5,-2.5,2.5,5]:
    model('city-roads','light-curved',(x,-1.8,-0.05),1.15)

# Boardwalk and moored rowboats, all from the Pirate Kit.
for x in range(-3,4):
    model('pirate','structure-platform-dock',(x*0.7,-1.45,-0.05),0.7)
for x,y,n,r in [(-3.3,-2.8,'boat-row-large',0.25),(3.4,-2.8,'boat-row-small',-0.3),(-0.8,-3.2,'boat-row-small',0.1)]:
    model('pirate',n,(x,y,-0.06),1.1,r)
for x in [-1.7,1.7]:
    model('pirate','barrel',(x,-1.45,0.1),0.5)

def lamp(name, typ, loc, energy, color, size=1):
    data=bpy.data.lights.new(name,typ); data.energy=energy; data.color=color
    if typ=='AREA': data.shape='DISK'; data.size=size
    obj=bpy.data.objects.new(name,data); scene.collection.objects.link(obj); obj.location=loc
    obj.rotation_euler=(Vector((0,0,0))-obj.location).to_track_quat('-Z','Y').to_euler()
    return obj
sun=lamp('Warm sun','SUN',(-8,-10,18),2.4,(1.0,0.82,0.64)); sun.data.angle=math.radians(10)
fill=lamp('Sky fill','AREA',(3,-2,13),900,(0.72,0.86,1),10)
# Lighting variants leave every placed model and the camera unchanged.
time_of_day = os.environ.get('DISTRICT_TIME', 'day')
if time_of_day == 'sunset':
    bg.inputs['Color'].default_value = (0.24, 0.38, 0.50, 1)
    bg.inputs['Strength'].default_value = 0.75
    sun.location = (-12, -8, 5)
    sun.rotation_euler = (Vector((0,0,0)) - sun.location).to_track_quat('-Z','Y').to_euler()
    sun.data.energy = 3.5
    sun.data.color = (1.0, 0.52, 0.28)
    sun.data.angle = math.radians(7)
    fill.data.color = (0.52, 0.42, 0.8)
    fill.data.energy = 420
elif time_of_day == 'night':
    bg.inputs['Color'].default_value = (0.045, 0.24, 0.28, 1)
    bg.inputs['Strength'].default_value = 0.8
    sun.location = (8, 3, 12)
    sun.rotation_euler = (Vector((0,0,0)) - sun.location).to_track_quat('-Z','Y').to_euler()
    sun.data.energy = 0.65
    sun.data.color = (0.38, 0.55, 1.0)
    fill.data.energy = 250
    fill.data.color = (0.3, 0.46, 1.0)
    for x in [-5, -2.5, 2.5, 5]:
        light = lamp('Street lamp glow', 'POINT', (x,-1.8,1.8), 130, (1.0,0.52,0.22))
        light.data.shadow_soft_size = 0.45
elif time_of_day != 'day':
    raise ValueError('DISTRICT_TIME must be day, sunset or night')
camdata=bpy.data.cameras.new('Camera'); cam=bpy.data.objects.new('Camera',camdata); scene.collection.objects.link(cam)
target=Vector((0,0.5,0)); cam.location=(0,-9,22); cam.rotation_euler=(target-cam.location).to_track_quat('-Z','Y').to_euler()
camdata.type='ORTHO'; camdata.ortho_scale=21; scene.camera=cam
scene.render.image_settings.file_format='PNG'
scene.render.image_settings.color_mode='RGB'
scene.render.filepath=os.environ.get('OUTPUT',str(ROOT/'assets'/({'day':'district.png', 'sunset':'sunset.png', 'night':'night.png'}[time_of_day])))
bpy.ops.render.render(write_still=True)
