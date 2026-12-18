Shader "PB/Zoe/Still Mirror" {
 Properties {
 [NoScaleOffset] _DetailTex("Texture mask (RGB + Alpha)",2D)="white"{}
 _Reflectivity("Reflectivity",Range(0,1))=.22
 _Blur("Softness",Range(0,5))=.8
 _Ripple("Ripple",Range(0,0.01))=.0006
 _Speed("Ripple speed",Range(-2,2))=.25
 _Wash("Indigo wash",Color)=(.023,.019,.064,1)
 [HideInInspector] _Mirror("Mirror",2D)="black"{}
 }
 SubShader {
 Tags {"Queue"="Transparent-100" "RenderType"="Transparent"}
 Blend One One ZWrite Off ColorMask RGB
 Pass{
 CGPROGRAM
 #pragma vertex vert
 sampler2D _DetailTex;
 #pragma fragment frag
 #include "UnityCG.cginc"
 float _Reflectivity,_Blur,_Ripple,_Speed;
 float4 _Wash,_Mirror_TexelSize;
 sampler2D _Mirror;
 struct v2f{float4 pos:SV_POSITION;float4 screen:TEXCOORD0;float2 world:TEXCOORD1;};
 v2f vert(appdata_base v){v2f o;o.pos=UnityObjectToClipPos(v.vertex);o.screen=ComputeScreenPos(o.pos);o.world=mul(unity_ObjectToWorld,v.vertex).xz;return o;}
 float4 frag(v2f i):SV_Target{
 float2 uv=i.screen.xy/i.screen.w;
 float t=_Time.y*_Speed;
 float2 w=i.world;
 uv.x+=_Ripple*sin(w.y*19+w.x*7+t*4)*sin(w.x*3-w.y*4+t);
 float2 d=_Blur*_Mirror_TexelSize.xy;
 float3 refl=tex2D(_Mirror,uv).rgb*.44;
 refl+=.14*(tex2D(_Mirror,uv+d).rgb+tex2D(_Mirror,uv-d).rgb+tex2D(_Mirror,uv+d*float2(1,-1)).rgb+tex2D(_Mirror,uv-d*float2(1,-1)).rgb);
 float4 maskTex=tex2D(_DetailTex,frac(w*.1));
 return float4(refl*_Reflectivity+_Wash.rgb*.78,0)*maskTex*maskTex.a;
 }
 ENDCG
 }
 }
}
