Shader "PB/Zoe/Moon Floor" {
 Properties {
 [NoScaleOffset] _DetailTex("Texture mask (RGB + Alpha)",2D)="white"{}
 _Reflectivity("Reflectivity",Range(0,1))=.22
 _Blur("Softness",Range(0,5))=.8
 _Ripple("Ripple",Range(0,0.01))=.0006
 _Speed("Sand drift",Range(-2,2))=.25
 _Dust("Distant sand",Range(0,1))=.19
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
 float _Reflectivity,_Blur,_Ripple,_Speed,_Dust;
 float4 _Wash,_Mirror_TexelSize;
 sampler2D _Mirror;
 struct v2f{float4 pos:SV_POSITION;float4 screen:TEXCOORD0;float2 world:TEXCOORD1;};
 v2f vert(appdata_base v){v2f o;o.pos=UnityObjectToClipPos(v.vertex);o.screen=ComputeScreenPos(o.pos);o.world=mul(unity_ObjectToWorld,v.vertex).xz;return o;}
 float hash(float2 p){float3 q=frac(p.xyx*float3(.1031,.103,.0973));q+=dot(q,q.yzx+33.33);return frac((q.x+q.y)*q.z);}
 float4 frag(v2f i):SV_Target{
 float2 uv=i.screen.xy/i.screen.w;
 float t=_Time.y*_Speed;
 float2 w=i.world;
 uv.x+=_Ripple*sin(w.y*19+w.x*7+t*4)*sin(w.x*3-w.y*4+t);
 float2 d=_Blur*_Mirror_TexelSize.xy;
 float3 refl=tex2D(_Mirror,uv).rgb*.44;
 refl+=.14*(tex2D(_Mirror,uv+d).rgb+tex2D(_Mirror,uv-d).rgb+tex2D(_Mirror,uv+d*float2(1,-1)).rgb+tex2D(_Mirror,uv-d*float2(1,-1)).rgb);
 float2 p=w*float2(3,2)+float2(t*.6,t);
 float2 cell=floor(p);
 float seed=hash(cell);
 float2 q=frac(p)-.12-.76*float2(hash(cell+23),hash(cell-17));
 float dust=step(.83,seed)*exp2(-dot(q,q)*540)*(.55+.45*sin(seed*40+t*5));
 float cloud=.5+.25*sin(w.x*.42+w.y*.49+t)+.25*sin(w.y*.64-w.x*.18-t*.43);
 float4 maskTex=tex2D(_DetailTex,frac(w*.1));
 return float4(refl*_Reflectivity+_Wash.rgb*(.25+cloud)+float3(.43,.62,1)*dust*_Dust*cloud,0)*maskTex*maskTex.a;
 }
 ENDCG
 }
 }
}
