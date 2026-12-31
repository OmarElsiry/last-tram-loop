"""Render the three Kenney train-kit trams as transparent gameplay sprites.
Requires bpy; all geometry and materials come from the bundled CC0 GLBs.
"""
import bpy
import math
from pathlib import Path
from mathutils import Vector
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
MODELS = ('train-tram-classic', 'train-tram-modern', 'train-tram-round')

for index, name in enumerate(MODELS, 1):
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete(use_global=False)
    scene = bpy.context.scene
    bpy.ops.import_scene.gltf(filepath=str(ROOT / 'packs' / 'train-kit' / (name + '.glb')))
    meshes = [obj for obj in scene.objects if obj.type == 'MESH']
    bpy.context.view_layer.update()
    corners = [obj.matrix_world @ Vector(corner) for obj in meshes for corner in obj.bound_box]
    center = sum(corners, Vector()) / len(corners)
    camera_data = bpy.data.cameras.new('Sprite camera')
    camera = bpy.data.objects.new('Sprite camera', camera_data)
    scene.collection.objects.link(camera)
    # Slightly off the side, so the front faces right and both ends remain legible.
    direction = Vector((-1.0, -0.12, math.tan(math.radians(54))))
    camera.location = center + direction * 10
    camera.rotation_euler = (center - camera.location).to_track_quat('-Z', 'Y').to_euler()
    camera_data.type = 'ORTHO'
    scene.camera = camera
    # Frame the projected bounding box, using the narrower of the two margins.
    inverse = camera.matrix_world.inverted()
    bpy.context.view_layer.update()
    inverse = camera.matrix_world.inverted()
    projected = [inverse @ point for point in corners]
    minx, maxx = min(p.x for p in projected), max(p.x for p in projected)
    miny, maxy = min(p.y for p in projected), max(p.y for p in projected)
    camera.location += camera.rotation_euler.to_matrix() @ Vector(((minx+maxx)/2, (miny+maxy)/2, 0))
    camera_data.ortho_scale = max((maxx-minx)/0.94, (maxy-miny)/(0.90 * 160/256))
    world = bpy.data.worlds.new('Neutral studio') if not bpy.data.worlds else bpy.data.worlds[0]
    scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes.get('Background')
    bg.inputs['Color'].default_value = (0.8, 0.85, 1.0, 1)
    bg.inputs['Strength'].default_value = 0.65
    light_data = bpy.data.lights.new('Key light', 'AREA')
    light_data.energy = 450
    light_data.shape = 'DISK'
    light_data.size = 5
    light = bpy.data.objects.new('Key light', light_data)
    scene.collection.objects.link(light)
    light.location = (-5, -4, 8)
    light.rotation_euler = (center - light.location).to_track_quat('-Z', 'Y').to_euler()
    scene.render.engine = 'CYCLES'
    scene.cycles.samples = 96
    scene.cycles.use_denoising = False
    scene.render.threads_mode = 'FIXED'
    scene.render.threads = 3
    scene.render.resolution_x, scene.render.resolution_y = 256, 160
    scene.render.resolution_percentage = 100
    scene.render.film_transparent = True
    scene.render.image_settings.file_format = 'PNG'
    scene.render.image_settings.color_mode = 'RGBA'
    scene.view_settings.view_transform = 'AgX'
    scene.render.filepath = str(ROOT / 'assets' / f'car{index}.png')
    # Fit the actual visible silhouette rather than the conservative mesh boxes.
    scene.cycles.samples = 16
    bpy.ops.render.render(write_still=True)
    with Image.open(scene.render.filepath) as preview:
        left, top, right, bottom = preview.getchannel('A').getbbox()
    factor = max((right - left) / (256 * 0.94), (bottom - top) / (160 * 0.95))
    camera_data.ortho_scale *= factor
    scene.cycles.samples = 96
    bpy.ops.render.render(write_still=True)
