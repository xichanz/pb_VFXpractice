Shader "PB/Zoe/Burst Ripple"
{
    Properties
    {
        _MainTex("Texture mask",2D)="white"{}
        [HDR] _Tint("Filament color",Color)=(.35,.49,1.1,1)
        _Power("Intensity",Range(0,4))=.95
        _Count("Radial lines",Range(32,260))=158
        _Width("Line width",Range(.06,.47))=.18
        _Bend("Wave bend",Range(0,2))=.85
        _Flow("Wave speed",Range(-12,12))=1.4
        _Spread("Expansion speed",Range(.5,6))=2.7
        _Gap("Broken edges",Range(0,1))=.38
        _Arc("Lower arc visibility",Range(0,1))=.16
    }
    SubShader
    {
        Tags {"Queue"="Transparent+4" "RenderType"="Transparent" "IgnoreProjector"="True"}
        Blend One One Cull Off ZWrite Off ColorMask RGB
        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            float _Power,_Count,_Width,_Bend,_Flow,_Spread,_Gap,_Arc;
            float4 _Tint,_MainTex_ST;
            sampler2D _MainTex;
            struct Out {float4 pos:SV_POSITION;float2 uv:TEXCOORD0; float4 col:COLOR;};
            Out vert(appdata_full v){
                Out o;
                o.pos=UnityObjectToClipPos(v.vertex);
                o.uv=v.texcoord.xy;
                o.col=v.color;
                return o;
            }
            float4 frag(Out i):SV_Target{
                float2 p=i.uv*2-1;
                float r=length(p);
                float a=atan2(p.y,p.x+.00001);
                // Use the particle's alpha clock so Restart and Timeline evaluate the same wave.
                float age=1-saturate(i.col.a);
                float time=age*_Flow;
                float travel=1-pow(1-age,_Spread);
                float crest=.15+.61*travel;
                float ripple=sin(5*a+time*4.2)+.52*sin(9*a-time*6.5)+.26*sin(15*a+time*3);
                float d=r-crest-.056*ripple*_Bend;
                float bend=sin(12*d-time*5+sin(a*3))*sin(4*a+time);
                float phase=(a+.037*bend*_Bend)*round(_Count)/6.2831853;
                float pixel=min(.5,fwidth(phase)*.5);
                float stripe=1-smoothstep(max(0,_Width-pixel),_Width+pixel+.001,abs(frac(phase+.5)-.5));
                stripe=lerp(stripe,_Width*2,smoothstep(.29,.49,pixel));
                float groups=.5+.32*sin(a*7+time*4)+.18*cos(13*a-6*time);
                float band=exp2(-pow(abs((d+.055)/.18),2));
                float gate=smoothstep(.015,.18,age)*pow(1-age,1.34);
                float arc=lerp(_Arc,1,smoothstep(-.28,.15,p.y));
                float visibility=arc*gate*smoothstep(.08,.27,r)*(1-smoothstep(.82,.99,r));
                float light=stripe*band*visibility*lerp(1,smoothstep(.11,.84,groups),_Gap);
                float4 mask=tex2D(_MainTex,TRANSFORM_TEX(i.uv,_MainTex));
                return float4(i.col.rgb*_Tint.rgb*_Tint.a*_Power*light*mask.rgb*mask.a,0);
            }
            ENDCG
        }
    }
}
