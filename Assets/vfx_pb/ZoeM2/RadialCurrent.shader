Shader "PB/Zoe/Radial Current"
{
    Properties
    {
        _MainTex("Spark texture",2D)="white"{}
        [HDR] _Color("Light",Color)=(.27,.64,1.28,1)
        _Power("Intensity",Range(0,4))=.72
        _Speed("Travel speed",Range(-10,10))=1.6
        _Radius("Radius",Range(5,27))=19
        _Bend("Spiral bend",Range(-1,1))=.42
        _Scale("Dot size",Range(.3,3))=1
        _Length("Streak length",Range(0,3))=1
        _Density("Stream density",Range(0,1))=.85
        _Idle("Idle brightness",Range(0,1))=.05
        [HideInInspector] _Envelope("Timeline",Vector)=(1,1,.21,0)
        _Blink("Twinkle",Range(0,1))=.46
    }
    SubShader
    {
        Tags {"Queue"="Transparent-80" "RenderType"="Transparent" "DisableBatching"="True"}
        Blend One One Cull Off ZWrite Off ColorMask RGB
        Pass
        {
            CGPROGRAM
            #pragma target 3.0
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"
            sampler2D _MainTex;
            float4 _Color,_MainTex_ST,_Envelope;
            float _Idle;
            float _Speed,_Radius,_Bend,_Scale,_Power,_Length,_Density,_Blink;
            struct Input {
                float4 vertex:POSITION;
                float2 uv:TEXCOORD0;
                float4 lane:TEXCOORD1;
                float4 spark:TEXCOORD2;
            };
            struct Interpolator { float4 pos:SV_POSITION; float2 uv:TEXCOORD0; float light:TEXCOORD1; };
            Interpolator vert(Input v){
                // Each group shares a direction and velocity. Its points have irregular spacing.
                float time=_Time.y;
                float t=frac(v.lane.y+time*_Speed*v.lane.z/_Radius);
                float expansion=saturate(_Envelope.y);
                float radius=t*_Radius*expansion;
                float angle=v.lane.x+_Bend*t*(1+.32*v.lane.w)+.024*sin(9*t+v.lane.x*2);
                float2 outward=float2(cos(angle),sin(angle));
                float2 side=float2(-outward.y,outward.x);
                float2 center=outward*radius+side*v.spark.x*expansion;
                float2 tangent=normalize(outward+side*t*(_Bend*(1+.32*v.lane.w)+.216*cos(9*t+2*v.lane.x)));
                float2 crossAxis=float2(-tangent.y,tangent.x);
                float2 q=v.uv*2-1;
                float2 delta=(q.y*crossAxis+q.x*tangent*(1+_Length*v.spark.z))*v.spark.y*_Scale*lerp(.23,1,expansion);
                float3 sparkPosition=float3(center.x+delta.x,.0,center.y+delta.y);
                Interpolator o;
                o.pos=UnityObjectToClipPos(float4(sparkPosition,1));
                o.uv=TRANSFORM_TEX(v.uv,_MainTex);
                float fade=smoothstep(.045,.19,t)*(1-smoothstep(.78,.995,t));
                float pulse=1-_Blink*(.5+.5*sin(time*3.8+v.spark.w*56+v.lane.x*11));
                float wave=smoothstep(0,_Envelope.z,expansion);
                float gain=lerp(_Idle,_Envelope.x,wave);
                o.light=gain*fade*pulse*v.spark.w*step(frac(v.lane.x*17.7),_Density);
                return o;
            }
            float4 frag(Interpolator i):SV_Target{
                float4 mask=tex2D(_MainTex,i.uv);
                return float4(_Color.rgb*_Color.a*_Power*i.light*mask.rgb*mask.a,0);
            }
            ENDCG
        }
    }
}
