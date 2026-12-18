Shader "PB/Zoe/Star Link"
{
 Properties {
 [NoScaleOffset] _DetailTex("Texture mask (RGB + Alpha)",2D)="white"{}
   _MainTex("Single star", 2D)="white"{}
   [HDR] _Color("Light",Color)=(.55,.78,1,1)
   _Power("Intensity",Range(0,5))=1
   [Toggle] _Ribbon("Ribbon",Float)=0
   _ScrollTex("Flow mask",2D)="white"{}
   _Scroll("UV scroll speed",Range(-12,12))=1
 }
 SubShader
 {
  Tags {"Queue"="Transparent+9" "IgnoreProjector"="True" "RenderType"="Transparent"}
  Blend One One ZWrite Off Cull Off ColorMask RGB
  Pass
  {
   CGPROGRAM
   #pragma vertex vert
 sampler2D _DetailTex;
   #pragma fragment frag
   #include "UnityCG.cginc"
   sampler2D _MainTex, _ScrollTex;
   float4 _Color, _ScrollTex_ST;
   float _Ribbon, _Scroll, _Power;
   struct v2f {float4 pos:SV_POSITION; float2 uv:TEXCOORD0; float4 color:COLOR;};
   v2f vert(appdata_full v){
    v2f o;
    o.pos=UnityObjectToClipPos(v.vertex);
    o.uv=v.texcoord.xy;
    o.color=v.color;
    return o;
   }
   float4 frag(v2f i):SV_Target{
    float light=tex2D(_MainTex,i.uv).r;
    if(_Ribbon>.5){
      float2 uv=TRANSFORM_TEX(i.uv,_ScrollTex);
      float pulse=tex2D(_ScrollTex,uv+float2(_Time.y*_Scroll,0)).g;
      float y=i.uv.y*2-1;
      light=exp2(-y*y*5)*(.36+1.55*pulse);
    }
    float4 maskTex=tex2D(_DetailTex,i.uv);
    return float4(maskTex.rgb*maskTex.a*i.color.rgb*i.color.a*_Color.rgb*_Color.a*_Power*light,0);
   }
   ENDCG
  }
 }
}
