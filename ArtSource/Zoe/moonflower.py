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
def petals(inner):
    pts=[]; faces=[]; uv=[]
    n=5 if inner else 6
    for j in range(n):
        rings=[]
        theta=2*pi*j/n+(.84 if inner else .19)
        for i,(t,width) in enumerate([(0,.045),(.17,.42),(.39,.87),(.58,1),(.74,.69),(.88,.34),(.968,.083),(1,.003)]):
            angle=theta+(.34 if not inner else -.38)*t*t
            direction=Vector((cos(angle),sin(angle),0))
            side=Vector((-sin(angle),cos(angle),0))
            if inner:
                r=.105+1.32*sin(t*1.62)-.32*t**5
                z=.075+2.22*t+.18*t*t
                half=.46*width
            else:
                r=.09+2.38*sin(t*1.51)+.06*t
                z=.045+.35*t+.14*sin(pi*t)+1.08*t**4
                half=.61*width
            z*=1+.083*sin(j*17+1)
            origin=direction*r+Vector((0,0,z))
            ring=[]
            # Asymmetric crown, narrow beveled margins and a closed pavilion.
            for u,h in [(-1,.01),(-.84,.13),(-.14,.45),(.56,.21),(1,.055),(.52,-.1),(.06,-.29),(-.74,-.1)]:
                rise=half*(h+u*(.18*sin(t*pi)+.14)+u*u*.17)
                v=origin+side*(u*half)+Vector((0,0,rise))
                v-=direction*(rise*(.78 if inner else .16+.5*t*t))
                ring.append(len(pts));pts.append(v);uv.append(((u+1)/2,t))
            rings.append(ring)
        for i,(a,b) in enumerate(zip(rings,rings[1:])):
            for k in range(8):
                l=(k+1)%8
                if (i+k+j)%2: faces.extend([(a[k],a[l],b[k]),(a[l],b[l],b[k])])
                else: faces.extend([(a[k],a[l],b[l]),(a[k],b[l],b[k])])
        for a in (rings[0],rings[-1]):
            for k in range(1,7):faces.append((a[0],a[k],a[k+1]))
    create('inner' if inner else 'outer',pts,faces,uv)
petals(False);petals(True)
# Floating cut stone with a four-point profile facing the presentation camera.
verts=[];faces=[];uv=[]
for j in range(8):
    a=j*pi/4
    x=cos(a)*(.46 if j%2==0 else .165)
    z=sin(a)*(.63 if j%2==0 else .165)
    verts.append((x,0,z));uv.append((x+.5,z*.74+.5))
for j in [-1,1]:
    k=len(verts);verts.append((0,j*.23,0));uv.append((.5,.5))
    for i in range(8):faces.append((k,i,(i+1)%8))
create("heart",verts,faces,uv)
bpy.ops.wm.save_as_mainfile(filepath=str(here/"moonflower.blend"))
bpy.ops.export_scene.fbx(filepath=str(here.parents[1]/'Assets/vfx_pb/mesh/moonflower_01_astra.fbx'),object_types={'MESH'},axis_forward='-Z',axis_up='Y',bake_space_transform=True,apply_scale_options='FBX_SCALE_ALL',bake_anim=False,add_leaf_bones=False)
