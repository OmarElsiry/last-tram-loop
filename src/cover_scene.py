"""Render the menu backdrop from the repository's Kenney CC0 GLB packs.
Run with bpy-enabled Python; set PREVIEW=1 for a small test render.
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
scene.cycles.samples = 32 if os.environ.get('PREVIEW') else 64
scene.cycles.use_denoising = False
scene.render.resolution_x = 640 if os.environ.get('PREVIEW') else 1280
scene.render.resolution_y = 360 if os.environ.get('PREVIEW') else 720
scene.render.resolution_percentage = 100
scene.view_settings.view_transform = 'AgX'
scene.world.color = (0.48, 0.65, 0.76)
world = scene.world
world.use_nodes = True
world.node_tree.nodes['Background'].inputs['Color'].default_value = (0.46,0.68,0.83,1)
world.node_tree.nodes['Background'].inputs['Strength'].default_value = 0.55

def model(pack, name, loc, scale=1, rot=0):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(ROOT/'packs'/pack/(name+'.glb')))
    created = set(bpy.data.objects)-before
    # Imported glTF roots hold the hierarchy; preserve internal transforms.
    for obj in created:
        if obj.parent is None:
            obj.location = loc
            obj.scale = (scale,)*3
            obj.rotation_euler[2] += rot
    return created

# A tiled street and platform made entirely from the supplied road models.
for x in range(-7,8):
    for y in range(-6,9):
        model('city-roads','road-square',(x,y,-0.11))
for y in range(-5,8):
    model('train-kit','track-detailed',(0,y,0))
model('train-kit','train-tram-classic',(0,0,0.08))
# The skyline sits on the far side of the tram, leaving sky for the menu.
for x,y,n,s in [(-5,4,'building-a',2.0),(-3,4.7,'building-c',2.1),(-1,5.5,'building-f',2.2),(1.4,5.7,'building-b',2.3),(3.7,5.3,'building-h',2.0),(5.8,4.7,'building-d',1.9),(-5.2,1.5,'building-e',1.7),(5.8,1.6,'building-g',1.7)]:
    model('city-commercial',n,(x,y,-0.09),s)
for x,y,s in [(-3,2.3,2),(-4.6,0.5,2.3),(2.7,3.5,2),(4.8,3.1,2.2),(4,-0.8,2.1),(-3,-1,1.8)]:
    model('city-suburban','tree-large',(x,y,-0.08),s)
for x,y in [(-1.6,-2.5),(-1.6,0.4),(-1.6,3.2),(1.8,2.8),(1.8,5.0)]:
    model('city-roads','light-curved',(x,y,-0.05),1.7)

def lamp(name, typ, loc, energy, color, size=1):
    data=bpy.data.lights.new(name,typ); data.energy=energy; data.color=color
    if typ=='AREA': data.shape='DISK'; data.size=size
    obj=bpy.data.objects.new(name,data); scene.collection.objects.link(obj); obj.location=loc
    obj.rotation_euler=(Vector((0,0,0.7))-obj.location).to_track_quat('-Z','Y').to_euler()
    return obj
sun=lamp('Late afternoon sun','SUN',(-5,-7,8),3.0,(1.0,0.73,0.48)); sun.data.angle=math.radians(12)
lamp('Soft sky fill','AREA',(3,-5,7),500,(0.75,0.85,1.0),6)
camdata=bpy.data.cameras.new('Camera'); cam=bpy.data.objects.new('Camera',camdata); scene.collection.objects.link(cam)
cam.location=(7,-10,3.6); target=Vector((-1.0,-0.8,1.05)); cam.rotation_euler=(target-cam.location).to_track_quat('-Z','Y').to_euler(); camdata.type='ORTHO'; camdata.ortho_scale=7.0; scene.camera=cam
scene.render.image_settings.file_format='PNG'
scene.render.filepath=os.environ.get('OUTPUT',str(ROOT/'assets/panorama.png'))
bpy.ops.render.render(write_still=True)
