Shader "PB/Zoe/Orbit Trail"
{
 Properties {
 [NoScaleOffset] _DetailTex("Texture mask (RGB + Alpha)",2D)="white"{}
    [Enum(Shadow,0,Silk,1,Constellation,2,Moons,3)] _Layer("Layer",Float)=2
    [HDR] _Tint("Body",Color)=(.08,.18,.72,1)
    [HDR] _Core("Highlights",Color)=(.58,.83,1.2,1)
    _Power("Intensity",Range(0,4))=1
    [Header(Trail UV)]
 _ScrollTex("Flow mask",2D)="white"{}
 _Scroll("UV scroll speed",Range(-12,12))=0
 _Contrast("Flow contrast",Range(0,1))=.84
 _Flow("Flow speed",Range(-12,12))=1
    _Width("Line width",Range(.1,3))=1
    _Offset("Across trail",Range(-.7,.7))=0
    _Bend("Arc height",Range(-1,1))=.5
    _Size("Star or moon radius",Range(.025,.25))=.09
    _Opacity("Shadow opacity",Range(0,1))=.55
    _Phase("Phase offset",Range(-3.14,3.14))=0
    [Toggle] _Reverse("Reverse phases",Float)=0
 }
 SubShader
 {
    Tags {"Queue"="Transparent+7" "RenderType"="Transparent" "IgnoreProjector"="True"}
    Blend One OneMinusSrcAlpha Cull Off ZWrite Off ColorMask RGB
    Pass
    {
    CGPROGRAM
    #pragma vertex vert
 sampler2D _DetailTex;
    #pragma fragment frag
    #pragma target 3.0
    #include "UnityCG.cginc"
    float _Layer,_Power,_Flow,_Width,_Offset,_Bend,_Size,_Opacity,_Phase,_Reverse;
     sampler2D _ScrollTex;
 float4 _ScrollTex_ST;
 float _Scroll,_Contrast;
 float4 _Tint,_Core;
    struct v2f {float4 pos:SV_POSITION; float2 uv:TEXCOORD0; float4 color:COLOR;};
    v2f vert(appdata_full v){
        v2f o;
        o.pos=UnityObjectToClipPos(v.vertex);
        o.uv=v.texcoord.xy;
        o.color=v.color;
        return o;
    }
    float bell(float x){return exp2(-x*x);}
    float curve(float x,float time){
        return sin(3.14159*x)*(_Bend+.095*sin(6*x+time))+_Offset;
    }
    float4 frag(v2f i):SV_Target{
        float x=saturate(i.uv.x),y=i.uv.y*2-1;
        float time=_Time.y*_Flow*.7+_Phase;
        float env=saturate(sin(x*3.14159));
        float fade=smoothstep(0,.24,env)*i.color.a;
        float dx=max(.00001,length(float2(ddx(x),ddy(x))));
        float dy=max(.00001,length(float2(ddx(y),ddy(y))));
        float aspect=clamp(dy/dx,1,24);
        float w=max(.007*_Width,dy*.64*_Width);
        float3 b=_Tint.rgb,c=_Core.rgb,col=0;
        float alpha=0;
        float offset=_Time.y*_Scroll;
        float2 uv=TRANSFORM_TEX(i.uv,_ScrollTex)+float2(offset,0);
        float3 stream=tex2D(_ScrollTex,uv).rgb;
        if(_Layer<1.5){
            float k=curve(x,time);
            float h=y-k;
            float sw=sin(7*x-time*1.6);
            float span=.025+.32*env*(.84+.16*sw);
            if(_Layer<.5){
                float shape=bell(h/(span*1.35))*env;
                alpha=_Opacity*shape;
                col=b*shape*(.38+.3*sw);
            }else{
                float v=h/(.055+.27*env);
                float grain=pow(saturate(.5+.5*cos(v*17+7*x-time*2)),3);
                float sweep=saturate(.54+.46*sin(12*x-time*3+v*.6));
                col=b*bell(v)*(.15+grain*.45+sweep*.29);
                col+=c*bell((h-span*.66)/w)*sweep*.42;
                col*=env;
            }
        }else if(_Layer<2.5){
            // Connect irregularly spaced knots with straight segments.
            float2 knots[6]={float2(.035,0),float2(.19,.04),float2(.38,-.11),float2(.54,.075),float2(.79,-.035),float2(.98,0)};
            float linkLight=0;
            float2 prev=0;
            [unroll] for(int j=0;j<6;j++){
                float2 n=knots[j];
                n.y+=curve(n.x,time);
                if(j>0){
                    float f=saturate((x-prev.x)/(n.x-prev.x));
                    float v=y-lerp(prev.y,n.y,f);
                    linkLight=max(linkLight,step(prev.x,x)*step(x,n.x)*bell(v/w));
                }
                float2 q=(float2(x,y)-n)*float2(aspect,1);
                q/=max(_Size,2*dy);
                float pulse=.74+.26*sin(time*3+4*j);
                q*=1.24;
                float star=bell(length(q)*3.1)+.68*(bell(q.x*13)*bell(q.y)+bell(q.y*13)*bell(q.x));
                col+=pulse*(star*c+b*.36*bell(length(q)*.86));
                prev=n;
            }
            col+=c*linkLight*(.29+.22*env);
        }else{
            float h=y-curve(x,time);
            col=b*bell(h/w)*(.24+lerp(.3,stream.g,.84)*.76);
            [unroll] for(int j=0;j<4;j++){
                float s=frac(.25*j-offset*.6);
                float phase=saturate((s-.18)/.67);
                phase=lerp(phase,1-phase,_Reverse);
                float2 q=float2((x-s)*aspect,y-curve(s,time))/_Size;
                float aa=clamp(dy/_Size,.025,.65);
                float disk=1-smoothstep(1-aa,1+aa,length(q));
                float occult=length(q+float2(.92,.39)*(2.10-1.65*phase));
                float mask=smoothstep(1-aa,1+aa,occult);
                float light=disk*mask*smoothstep(.06,.20,s);
                col=col*(1-disk)+c*light+b*(.27*bell(length(q)*.62)+.56*light);
            }
            fade*=smoothstep(1.6,3.8,aspect);
        }
        if(_Layer<1.5){
            float gain=lerp(1,.22+stream.r*1.52+stream.g*.67,_Contrast);
            col*=gain;
            alpha*=saturate(gain);
            if(_Layer>.5)col+=b*stream.b*env*bell((y-curve(x,time))/.26)*_Contrast;
        }
        fade*=1-smoothstep(.88,1,abs(y));
        float4 maskTex=tex2D(_DetailTex,i.uv);
        return float4(col*i.color.rgb*_Power*fade*maskTex.rgb,alpha*fade)*maskTex.a;
    }
    ENDCG
    }
 }
}
