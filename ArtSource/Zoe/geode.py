"""Run with Blender 4.4 --background --factory-startup --python moonflower.py"""
import bpy, math
from pathlib import Path
from math import sin, cos, pi
from mathutils import Vector
here=Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
def create(name,points,faces,uv):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(points,[],faces)
    mesh.update()
    layer=mesh.uv_layers.new(name='Petal')
    for loop in mesh.loops:
        layer.data[loop.index].uv=uv[loop.vertex_index]
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active=obj
    obj.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.object.mode_set(mode='OBJECT')
    obj.select_set(False)
    print(name,len(mesh.polygons),'triangles')
# Closed asymmetric hexagonal crystals with staggered bevels and sloping caps.
verts=[];faces=[];uv=[]
def crystal(x,y,z,r,h,lean,phase):
    off=len(verts)
    for row,(height,radius) in enumerate([(0,.62),(.26,1),(.76,.91),(.96,.58)]):
        for i in range(6):
            a=phase+i*pi/3+.09*row
            t=height+cos(a)*(.125 if row==2 else .058 if row==3 else .015)
            X=x+cos(a)*radius*r+lean*t
            Z=z+sin(a)*radius*r*.86+.07*t*sin(phase)
            Y=y+h*t
            verts.append((X,-Z,Y));uv.append((.5+.44*cos(a),Y/2.55))
    for j in range(3):
        for i in range(6):
            a=off+6*j+i;b=off+6*j+(i+1)%6
            faces.extend([(a,b,b+6),(a,b+6,a+6)])
    for k in (off,off+18):
        for i in range(1,5):faces.append((k,k+i,k+i+1))
crystal(0,.03,0,.53,2.44,.06,.73)
for i in range(7):
    a=i*2*pi/7
    crystal(.34*cos(a),.02,.37*sin(a),.32+.05*cos(i*7),1.44+.47*cos(i*2.7),.36*cos(a),a)
for i in range(6):
    a=i*2*pi/6+.25
    crystal(.61*cos(a),.01,.53*sin(a),.26,.58+.27*cos(i*2),.28*cos(a),a)
create("geode",verts,faces,uv)
create("fleck",[(-.51,0,-.39),(.51,0,-.26),(.1,0,.62),(0,.28,0)],[(0,1,2),(0,1,3),(1,2,3),(2,0,3)],[(0,0),(1,0),(.6,1),(.5,.4)])
bpy.ops.wm.save_as_mainfile(filepath=str(here/"geode.blend"))
bpy.ops.export_scene.fbx(filepath=str(here.parents[1]/"Assets/vfx_pb/mesh/geode_01_astra.fbx"),object_types={"MESH"},axis_forward="-Z",axis_up="Y",bake_space_transform=True,apply_scale_options="FBX_SCALE_ALL",bake_anim=False,add_leaf_bones=False)