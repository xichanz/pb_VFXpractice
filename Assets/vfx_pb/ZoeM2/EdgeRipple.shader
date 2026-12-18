Shader "PB/Zoe/Edge Ripple"
{
 Properties {
    [HideInInspector] _MainTex("Scene",2D)="white"{}
    _Mask("Overlay mask",2D)="white"{}
    [HDR] _Tint("Tint",Color)=(.31,.55,1,1)
    _Strength("Brightness",Range(0,2))=.46
    _Inner("Clear center",Range(.25,1))=.68
    _Soft("Feather",Range(.01,.6))=.36
    _Count("Radial lines",Range(50,420))=226
    _Width("Line width",Range(.02,.48))=.145
    _Bend("Wave bend",Range(0,3))=.78
    _Flow("Wave speed",Range(-12,12))=1.4
    _Distort("Refraction",Range(0,.035))=.004
    _Shade("Edge darkening",Range(0,1))=.18
 }
 SubShader {
    Cull Off ZWrite Off ZTest Always
    Pass {
      CGPROGRAM
      #pragma vertex vert_img
      #pragma fragment frag
      #pragma target 3.0
      #include "UnityCG.cginc"
      sampler2D _MainTex,_Mask;
      float4 _Tint,_Mask_ST;
      float _Strength,_Inner,_Soft,_Count,_Width,_Bend,_Flow,_Distort,_Shade,_Phase,_Weight;
      float4 frag(v2f_img i):SV_Target {
          float2 p=i.uv*2-1;
          float a=atan2(p.y,p.x+.00001);
          float r=pow(dot(pow(abs(p),4),float2(1,1)),.25);
          float time=_Phase*_Flow;
          float ripple=sin(5*a+time*4.2)+.52*sin(9*a-time*6.5)+.26*sin(15*a+time*3);
          float d=r-.056*ripple*_Bend;
          float bend=sin(12*d-time*5+sin(a*3))*sin(4*a+time);
          float phase=(a+.037*bend*_Bend)*round(_Count)/6.2831853;
          float pixel=min(.5,fwidth(phase)*.5);
          float stripe=1-smoothstep(max(0,_Width-pixel),_Width+pixel+.001,abs(frac(phase+.5)-.5));
          float groups=.5+.32*sin(a*7+time*4)+.18*cos(13*a-6*time);
          float mask=smoothstep(_Inner,_Inner+_Soft,d)*_Weight*tex2D(_Mask,TRANSFORM_TEX(i.uv,_Mask)).r;
          float4 c=tex2D(_MainTex,saturate(i.uv+p*_Distort*mask*bend));
          float wave=.5+.5*cos(d*32-time*9);
          c.rgb=c.rgb*(1-mask*_Shade)+mask*_Tint.rgb*_Strength*(.13+groups*(stripe+.18)*(.37+.63*wave));
          return c;
      }
      ENDCG
    }
 }
}