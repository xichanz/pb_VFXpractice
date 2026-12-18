using UnityEngine;
using UnityEngine.Playables;

[ExecuteAlways, RequireComponent(typeof(Camera)), DisallowMultipleComponent]
public sealed class BurstEdgeOverlay : MonoBehaviour
{
    public PlayableDirector timeline;
    public Material overlay;
    [Min(0)] public float startTime=5.516667f;
    [Min(.01f)] public float duration=.76f;
    public AnimationCurve intensity=new AnimationCurve(
        new Keyframe(0,0),new Keyframe(.09f,1),new Keyframe(.38f,.54f),new Keyframe(1,0));
    [Range(0,1)] public float previewPhase;
    public bool manualPreview;
    Material instance;
    void OnRenderImage(RenderTexture src, RenderTexture dst)
    {
        float t=manualPreview ? previewPhase :
            timeline && timeline.playableGraph.IsValid() ? ((float)timeline.time-startTime)/Mathf.Max(.01f,duration) : -1;
        if(t<=0 || t>=1 || !overlay || !overlay.shader.isSupported){
            Graphics.Blit(src,dst);
            return;
        }
        if(!instance || instance.shader!=overlay.shader){
            OnDisable();
            instance=new Material(overlay){hideFlags=HideFlags.HideAndDontSave};
        }
        instance.CopyPropertiesFromMaterial(overlay);
        instance.SetFloat("_Phase",t);
        instance.SetFloat("_Weight",intensity.Evaluate(t));
        Graphics.Blit(src,dst,instance);
    }
    void OnDisable()
    {
        if(!instance)return;
        if(Application.isPlaying)Destroy(instance);
        else DestroyImmediate(instance);
        instance=null;
    }
}