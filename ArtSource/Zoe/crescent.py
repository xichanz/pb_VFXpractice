"""Run with Blender 4.4 --background --factory-startup --python crescent.py"""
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
# A tapered, closed moon with a ridged front, a back pavilion and bevels.
points=[];faces=[];uv=[]
steps=36
profile=[(0,0),(.12,-.59),(.36,-1),(.83,-.67),(1,0),(.78,.58),(.48,.91),(.09,.41)]
n=len(profile)
for j in range(steps+1):
    t=j/steps
    a=(t-.5)*4.99+.42
    taper=sin(pi*t)**1.31
    for s,d in profile:
        r=.403-(.003+.166*taper)*(1-s)
        y=(.003+.088*taper)*d
        points.append((cos(a)*r,y,sin(a)*r))
        uv.append((s,t))
for j in range(steps):
    for k in range(n):
        a=j*n+k;b=j*n+(k+1)%n
        if (k+j)%2:faces.extend([(a,b,b+n),(a,b+n,a+n)])
        else:faces.extend([(a,b,a+n),(b,b+n,a+n)])
for i in [0,steps*n]:
    for k in range(1,n-1):faces.append((i,i+k,i+k+1))
create("crescent",points,faces,uv)
bpy.ops.wm.save_as_mainfile(filepath=str(here/"crescent.blend"))
bpy.ops.export_scene.fbx(filepath=str(here.parents[1]/"Assets/vfx_pb/mesh/crescent_01_astra.fbx"),object_types={"MESH"},axis_forward="-Z",axis_up="Y",bake_space_transform=True,apply_scale_options="FBX_SCALE_ALL",bake_anim=False,add_leaf_bones=False)