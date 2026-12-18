Shader "PB/Zoe/Moon Prism"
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
        _Rim("Fresnel",Range(0,4))=1.55
        _Band("Glint speed",Range(0,5))=1.5
        _Seam("Edge width",Range(.001,.06))=.017
        _Fracture("Fracture map",2D)="gray"{}
        _Opacity("Glass opacity",Range(0,1))=.53
        _FresnelPower("Fresnel exponent",Range(.4,5))=1.45
        _Split("Fracture spread",Range(0,1))=.76
        _Crack("Crack light",Range(0,3))=.92
        _Spec("Reflection",Range(0,3))=1
        [Enum(Petal,0,Crown,1,Shard,2,Crescent,3)] _Part("Cut",Float)=0
    }
    SubShader
    {
        Tags {"Queue"="Transparent-12" "RenderType"="Transparent" "IgnoreProjector"="True"}
        Blend SrcAlpha OneMinusSrcAlpha
        ColorMask RGB
        Cull Off ZWrite On
        Pass
        {
            CGPROGRAM
            #pragma target 3.0
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"
            sampler2D _MainTex,_NoiseTex,_Fracture;
            float4 _Fracture_ST;
            float _Opacity,_FresnelPower,_Split,_Crack,_Spec;
            float4 _MainTex_ST,_NoiseTex_ST,_Base,_Body,_Fire,_Edge;
            float _Grow,_Fall,_Roughness,_Intensity,_Rim,_Band,_Seam,_Part;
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
                // The mask stays fixed on each petal while the fracture front moves.
                float2 cell=TRANSFORM_TEX(uv,_Fracture);
                float facet=sqrt(saturate(tex2D(_Fracture,cell).r));
                float growth=lerp(-.22,1.22,saturate(age/_Grow))-uv.y+(grain-.5)*_Roughness;
                float progress=saturate((age-_Fall)/(1-_Fall));
                float damage=lerp(uv.y,smoothstep(.04,.88,facet),_Split);
                float left=1.04-pow(progress,.87)*1.12-damage;
                float remaining=_Part>1.5?1:min(growth,left);
                clip(min(remaining,tex.a-.01));
                float3 N=normalize(cross(ddy(i.world),ddx(i.world)));
                float3 V=normalize(_WorldSpaceCameraPos-i.world);
                float3 R=reflect(-V,N);
                float rim=pow(saturate(1-abs(dot(N,V))),_FresnelPower+.63);
                float sky=saturate(.47+.45*R.y-.24*R.x);
                float stripe=R.x*.55+R.y*.82+R.z*.33;
                float shine=bell((stripe-.53+.24*sin(age*7))/.109)+.58*bell((stripe+.54)/.062);
                float caustic=bell((uv.y+.19*uv.x+.21*N.y-frac(age*_Band)*1.78+.28)/.051);
                float ridge=bell((uv.x-.5)/_Seam);
                float cut=bell(min(uv.x,1-uv.x)/_Seam);
                float3 glass=lerp(_Base.rgb,_Body.rgb,.035+.68*sky*sky+.16*facet);
                glass+=_Fire.rgb*(.06+.31*bell((stripe+.13)/.32));
                float edgeLight=_Rim*rim*.83+_Spec*(.58*shine+.37*caustic);
                if(_Part<.5)edgeLight+=.6*cut+.19*ridge;
                if(_Part>.5 && _Part<1.5)edgeLight+=.87*bell(length(uv-.5)*8);
                if(_Part<1.5)edgeLight+=_Crack*(bell(growth/.032)+smoothstep(0,.12,progress)*bell(left/.032));
                float opacity=saturate(_Opacity+rim*.48+edgeLight*.22);
                if(_Part>2.5){
                    float outline=bell(min(uv.x,1-uv.x)/_Seam);
                    edgeLight+=outline*.95+.32*bell((uv.x-.36)/_Seam);
                    opacity=saturate(opacity+.42*outline)*(1-smoothstep(.94,1,age));
                }
                else if(_Part>1.5) opacity*=1-smoothstep(.58,1,age);
                else opacity*=1-smoothstep(.82,1,progress);
                float3 light=glass+_Edge.rgb*edgeLight;
                if(_Part<1.5) light*=.62+.31*smoothstep(.7,1.8,edgeLight);
                return float4(light*tex.rgb*_Intensity*i.col.rgb,opacity*tex.a);
            }
            ENDCG
        }
    }
}