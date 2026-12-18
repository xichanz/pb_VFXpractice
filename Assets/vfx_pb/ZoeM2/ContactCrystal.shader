Shader "PB/Zoe/Contact Crystal"
{
 Properties{
    _Color("Original tint",Color)=(1,1,1,1)
    _MainTex("Original albedo",2D)="white"{}
    _Glossiness("Original smoothness",Range(0,1))=.5
    _Metallic("Original metal",Range(0,1))=0
    _Freeze("Crystal coverage",Range(0,1))=0
    _Thaw("Top down release",Range(0,1))=0
    _Height("Model height",Range(.1,5))=2.08
    _Contact("Impact XYZ (rest pose)",Vector)=(0,1.17,-.18,0)
    _Radius("Travel radius",Range(.4,2.5))=1.65
    _Feather("Transition softness",Range(.005,.3))=.065
    _Relief("Raised facets",Range(0,.13))=.056
    _Cuts("Facet map",2D)="gray"{}
    _Scale("Facet tiling",Range(.15,3))=.77
    _Breakup("Uneven edge",Range(0,.5))=.205
    [HDR]_Body("Crystal body",Color)=(.065,.23,.76,1)
    [HDR]_Edge("Rim and front",Color)=(.37,.87,1.65,1)
    [HDR]_Violet("Internal reflection",Color)=(.19,.09,.63,1)
    _Fresnel("Fresnel",Range(0,3))=1.14
    _Shine("Facet highlights",Range(0,3))=.94
 }
 SubShader {
    Tags { "RenderType"="Opaque" "Queue"="Geometry" }
    CGPROGRAM
    #pragma surface surf Standard vertex:vert addshadow fullforwardshadows
    #pragma target 3.0
    #include "UnityCG.cginc"
    sampler2D _MainTex,_Cuts;
    float4 _Color,_Contact,_Body,_Edge,_Violet;
    float _Thaw,_Height,_Glossiness,_Metallic,_Freeze,_Radius,_Feather,_Relief,_Scale,_Breakup,_Fresnel,_Shine;
    struct Input {float2 uv_MainTex; float3 rest; float3 worldPos; float3 worldNormal;};
    float3 safeUnit(float3 v){return v*rsqrt(max(1e-16,dot(v,v)));}
    float2 projectCut(float3 p){return float2(p.x+.63*p.z,p.y-.38*p.z)*_Scale;}
    float front(float3 p,float grain){
        float freeze=lerp(-.35,_Radius,_Freeze)-distance(p,_Contact.xyz);
        float release=lerp(_Height+.23,-.23,_Thaw)-p.y;
        return min(freeze,release)+(grain-.47)*_Breakup;
    }
    void vert(inout appdata_full v,out Input o){
        UNITY_INITIALIZE_OUTPUT(Input,o);
        // Extra UV channel follows the original skin weights without changing the FBX.
        o.rest=v.texcoord2.xyz;
        if(_Freeze>0){
            float grain=sqrt(saturate(tex2Dlod(_Cuts,float4(projectCut(o.rest),0,1)).r));
            float mask=smoothstep(-max(.005,_Feather),max(.005,_Feather),front(o.rest,grain));
            float rise=smoothstep(.26,.88,grain);
            v.vertex.xyz+=v.normal*(_Relief*mask*rise);
        }
    }
    void surf(Input i,inout SurfaceOutputStandard o){
        float3 base=tex2D(_MainTex,i.uv_MainTex).rgb*_Color.rgb;
        o.Albedo=base;
        o.Metallic=_Metallic;
        o.Smoothness=_Glossiness;
        o.Alpha=1;
        if(_Freeze<=0)return;
        float2 uv=projectCut(i.rest);
        float grain=sqrt(saturate(tex2D(_Cuts,uv).r));
        float d=front(i.rest,grain);
        float mask=smoothstep(-max(.005,_Feather),max(.005,_Feather),d);
        float3 view=safeUnit(UnityWorldSpaceViewDir(i.worldPos));
        float3 n=safeUnit(i.worldNormal);
        float3 f=safeUnit(cross(ddy(i.worldPos),ddx(i.worldPos)));
        float3 cut=safeUnit(n*.3+f*sign(dot(f,n))*.7+float3(grain-.5,.26-grain*.46,0)*.77);
        float3 r=reflect(-view,cut);
        float rim=pow(1-saturate(dot(view,n)),2);
        float strip=exp2(-pow(abs((r.x+.58*r.y+.64*grain-.46)*8),2));
        float light=.12+.55*grain*grain+.26*saturate(r.y);
        float3 crystal=_Body.rgb*light+_Violet.rgb*(1-grain)*.43;
        float border=1-smoothstep(.001,max(.0065,_Feather*1.3),abs(d));
        o.Albedo=lerp(base,crystal*.36,mask);
        o.Emission=mask*(crystal*.84+_Edge.rgb*(_Fresnel*rim+.84*strip*_Shine)) + _Edge.rgb*border*1.25;
        o.Smoothness=lerp(_Glossiness,.83,mask);
        o.Metallic=lerp(_Metallic,.32,mask);
    }
    ENDCG
 }
 FallBack "Standard"
}