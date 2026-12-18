using UnityEngine;
[ExecuteAlways, RequireComponent(typeof(Renderer))]
public class MoonMirror : MonoBehaviour
{
    public Camera source;
    [Range(.2f,1)] public float resolution=.5f;
    Camera mirror;
    RenderTexture target;
    MaterialPropertyBlock props;
    static bool rendering;
    void OnWillRenderObject()
    {
        if(rendering || !source || Camera.current!=source) return;
        var surface=GetComponent<Renderer>();
        if(!surface.sharedMaterial || !surface.sharedMaterial.HasProperty("_Reflectivity") || surface.sharedMaterial.GetFloat("_Reflectivity")<=0) return;
        if(!mirror){
            var go=new GameObject("Moon reflection",typeof(Camera)){hideFlags=HideFlags.HideAndDontSave};
            mirror=go.GetComponent<Camera>();
            mirror.enabled=false;
        }
        int w=Mathf.Max(16,(int)(source.pixelWidth*resolution)),h=Mathf.Max(16,(int)(source.pixelHeight*resolution));
        if(!target || target.width!=w || target.height!=h){
            Release();
            target=new RenderTexture(w,h,16,RenderTextureFormat.DefaultHDR){hideFlags=HideFlags.HideAndDontSave};
        }
        mirror.CopyFrom(source);
        mirror.enabled=false;
        mirror.targetTexture=target;
        mirror.clearFlags=CameraClearFlags.SolidColor;
        mirror.backgroundColor=Color.black;
        mirror.allowMSAA=false;
        mirror.useOcclusionCulling=false;
        float y=transform.position.y;
        var flip=Matrix4x4.Scale(new Vector3(1,-1,1));
        flip.m13=2*y;
        mirror.transform.SetPositionAndRotation(flip.MultiplyPoint(source.transform.position),Quaternion.LookRotation(flip.MultiplyVector(source.transform.forward),-flip.MultiplyVector(source.transform.up)));
        var view=source.worldToCameraMatrix*flip;
        mirror.worldToCameraMatrix=view;
        Vector3 normal=view.MultiplyVector(Vector3.up).normalized;
        var plane=new Vector4(normal.x,normal.y,normal.z,-Vector3.Dot(normal,view.MultiplyPoint(Vector3.up*(y+.015f))));
        mirror.projectionMatrix=source.CalculateObliqueMatrix(plane);
        bool prev=GL.invertCulling;
        try {rendering=true;GL.invertCulling=!prev;mirror.Render();}
        finally {GL.invertCulling=prev;rendering=false;}
        if(props==null) props=new MaterialPropertyBlock();
        props.SetTexture("_Mirror",target);
        surface.SetPropertyBlock(props);
    }
    void Release(){
        if(!target)return;
        if(mirror)mirror.targetTexture=null;
        target.Release();
        if(Application.isPlaying)Destroy(target);else DestroyImmediate(target);
    }
    void OnDisable(){
        GetComponent<Renderer>().SetPropertyBlock(null);
        Release();
        if(!mirror)return;
        if(Application.isPlaying)Destroy(mirror.gameObject);else DestroyImmediate(mirror.gameObject);
    }
}
