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
# Double crown, narrow girdle and pavilion.
def stone(name,outline,levels):
    points=[];faces=[];uv=[];n=len(outline)
    for scale,depth,angle in levels:
        for x,z in outline:
            X=scale*(x*cos(angle)-z*sin(angle))
            Z=scale*(x*sin(angle)+z*cos(angle))
            points.append((X,depth,Z));uv.append((.5+X*.88,.5+Z*.72))
    for i in range(len(levels)-1):
        for k in range(n):
            a=i*n+k;b=i*n+(k+1)%n
            faces.extend([(a,b,b+n),(a,b+n,a+n)])
    for j in [-1,1]:
        a=0 if j<0 else (len(levels)-1)*n
        v=len(points);points.append((0,j*.39,0));uv.append((.5,.5))
        for i in range(n):faces.append((v,a+i,a+(i+1)%n))
    create(name,points,faces,uv)
outline=[(cos(i*pi/4)*(.51 if i%2==0 else .29),sin(i*pi/4)*(.68 if i%2==0 else .29)) for i in range(8)]
stone("crown",outline,[(.48,-.31,.12),(.94,-.065,0),(1,0,0),(.94,.065,0),(.48,.31,-.12)])
stone("flake",[(.03,.65),(.33,.13),(.16,-.34),(-.18,-.61),(-.29,.22)],[(1,-.03,0),(.61,.20,.31)])
bpy.ops.wm.save_as_mainfile(filepath=str(here/"prism.blend"))
bpy.ops.export_scene.fbx(filepath=str(here.parents[1]/"Assets/vfx_pb/mesh/prism_01_astra.fbx"),object_types={"MESH"},axis_forward="-Z",axis_up="Y",bake_space_transform=True,apply_scale_options="FBX_SCALE_ALL",bake_anim=False,add_leaf_bones=False)