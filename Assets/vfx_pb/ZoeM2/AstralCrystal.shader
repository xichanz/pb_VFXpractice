Shader "PB/Zoe/Astral Crystal"
{
    Properties
    {
        _MainTex("Crystal texture",2D)="white"{}
        _NoiseTex("Growth mask",2D)="gray"{}
        [HDR] _Base("Deep facets",Color)=(.012,.022,.115,1)
        [HDR] _Body("Glass",Color)=(.085,.23,.84,1)
        [HDR] _Edge("Cut edges",Color)=(.32,.84,1.6,1)
        [HDR] _Fire("Internal reflection",Color)=(.49,.18,1.24,1)
        _Intensity("Intensity",Range(0,4))=1
        _Grow("Growth fraction",Range(.04,.48))=.23
        _Fall("Dissolve start",Range(.5,.98))=.74
        _Roughness("Dissolve noise",Range(0,.55))=.21
        _Rim("Fresnel",Range(0,2))=.65
        _Band("Glint speed",Range(0,5))=1.5
        _Seam("Edge width",Range(.001,.06))=.017
        [Toggle] _Heart("Star core",Float)=0
    }
    SubShader
    {
        Tags {"Queue"="AlphaTest+5" "RenderType"="TransparentCutout" "IgnoreProjector"="True"}
        Cull Off ZWrite On
        Pass
        {
            CGPROGRAM
            #pragma target 3.0
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"
            sampler2D _MainTex,_NoiseTex;
            float4 _MainTex_ST,_NoiseTex_ST,_Base,_Body,_Fire,_Edge;
            float _Grow,_Fall,_Roughness,_Intensity,_Rim,_Band,_Seam,_Heart;
            struct vf {float4 pos:SV_POSITION; float2 uv:TEXCOORD0; float3 world:TEXCOORD1; float4 col:COLOR;};
            vf vert(appdata_full v){
                vf o;
                o.world=mul(unity_ObjectToWorld,v.vertex).xyz;
                o.pos=UnityObjectToClipPos(v.vertex);
                o.uv=v.texcoord.xy;
                o.col=v.color;
                return o;
            }
            float bell(float d){return exp2(-d*d);}
            float4 frag(vf i):SV_Target{
                float age=1-i.col.a;
                float2 uv=i.uv;
                float4 tex=tex2D(_MainTex,TRANSFORM_TEX(uv,_MainTex));
                float2 coord=TRANSFORM_TEX(uv,_NoiseTex);
                float grain=tex2D(_NoiseTex,coord+float2(.02,-.18)*age).r;
                float edge=min(saturate(age/_Grow),saturate((1-age)/(1-_Fall)));
                float threshold=lerp(-.29,1.29,edge)-uv.y;
                threshold+=(grain-.5)*_Roughness+.037*sin(uv.x*18+uv.y*6);
                float3 N=normalize(cross(ddy(i.world),ddx(i.world)));
                float3 V=normalize(_WorldSpaceCameraPos-i.world);
                float fresnel=pow(1-saturate(abs(dot(N,V))),2.7);
                float shade=.5+.5*sin(11*N.x+5*N.z+3*N.y);
                float shine=pow(saturate(abs(dot(N,normalize(float3(.3,.76,-.65))))),12);
                float ridge=bell((uv.x-.43)/_Seam);
                float cut=bell(min(uv.x,1-uv.x)/_Seam);
                float inside=tex2D(_NoiseTex,coord*float2(.64,1.3)-age*.19+N.xz*.12).b;
                float sweep=bell((uv.y+.18*uv.x+.13*N.y-frac(age*_Band)*1.62+.29)/.064);
                float3 glass=lerp(_Base.rgb,_Body.rgb,.09+.63*shade*shade+.23*uv.y);
                glass+=_Fire.rgb*(.18*bell((uv.y-.36+.15*N.y)/.19)+inside*.62+.08*shade);
                glass+=_Edge.rgb*(_Rim*fresnel+.94*cut+.38*ridge+.54*shine+.72*sweep);
                if(_Heart>.5)glass=lerp(_Body.rgb,_Edge.rgb,.1+.72*shade)+_Edge.rgb*(.95*bell(length(uv-.5)*6)+sweep);
                glass+=_Edge.rgb*bell(threshold/.038)*1.7;
                clip(min(threshold,tex.a-.01));
                return float4(tex.rgb*glass*_Intensity*i.col.rgb,1);
            }
            ENDCG
        }
    }
}
