using UnityEngine;

[ExecuteAlways,RequireComponent(typeof(MeshRenderer))]
public class StarCurrentEnvelope : MonoBehaviour
{
    [Range(0,1)] public float visibility=.05f;
    [Range(0,1)] public float reveal=0;
    [Range(.02f,.6f)] public float softness=.21f;
    MaterialPropertyBlock block;
    void OnEnable() => Apply();
    void OnValidate() => Apply();
    void OnDidApplyAnimationProperties() => Apply();
    void Apply(){
        var r=GetComponent<MeshRenderer>();
        if(!r)return;
        if(block==null)block=new MaterialPropertyBlock();
        r.GetPropertyBlock(block);
        block.SetVector("_Envelope",new Vector4(visibility,reveal,softness,0));
        r.SetPropertyBlock(block);
    }
    void OnDisable(){
        var r=GetComponent<MeshRenderer>();
        if(r)r.SetPropertyBlock(null);
    }
}
