Shader "PB/Zoe/Lunar"
{
 Properties {
 [NoScaleOffset] _DetailTex("Texture mask (RGB + Alpha)",2D)="white"{}
 [Enum(Crescent,0,Filaments,1,Nebula,2,Tide,3,Shard,4,Star,5)] _Mode("Shape",Float)=0
 [HDR] _Tint("Light",Color)=(0.2,0.4,1,1)
 [HDR] _Core("Hot edge",Color)=(0.65,0.9,1,1)
 _Power("Intensity",Range(0,5))=1
 _Width("Line width",Range(0.2,3))=1
 _Warp("Turbulence",Range(0,2))=1
 [Header(Trail UV)]
 _ScrollTex("Flow mask",2D)="white"{}
 _Scroll("UV scroll speed",Range(-12,12))=0
 _Contrast("Flow contrast",Range(0,1))=.84
 _Flow("Flow speed",Range(-12,12))=1
 _Fan("Fan strength",Range(0,3))=1
 _Density("Star density",Range(0,1))=0.46
 [Header(Impact)]
 _Spread("Expansion speed",Range(.3,2))=1
 _Curl("Curl",Range(0,2))=1
 _Breakup("Edge breakup",Range(0,2))=1
 [Toggle] _WaveOnly("Expansion only",Float)=0
 _Flash("Star flare",Range(0,3))=1
 _Phase("Phase",Range(0,6.28))=0
 }
 SubShader {
 Tags {"Queue"="Transparent+5" "RenderType"="Transparent" "IgnoreProjector"="True"}
 Blend One One Cull Off ZWrite Off ColorMask RGB
 Pass {
 CGPROGRAM
 #pragma vertex vert
 sampler2D _DetailTex;
 #pragma fragment frag
 #pragma target 3.0
 #include "UnityCG.cginc"
 float _WaveOnly,_Fan,_Spread,_Curl,_Breakup,_Flash; float _Mode,_Width,_Warp,_Flow,_Power,_Density,_Phase;
  sampler2D _ScrollTex;
 float4 _ScrollTex_ST;
 float _Scroll,_Contrast;
 float4 _Tint,_Core;
 struct v2f {float4 pos:SV_POSITION; float2 uv:TEXCOORD0;float4 col:COLOR;};
 v2f vert(appdata_full v){v2f o;o.pos=UnityObjectToClipPos(v.vertex);o.uv=v.texcoord.xy;o.col=v.color;return o;}
 float hash(float2 p){float3 q=frac(p.xyx*float3(.1031,.103,.0973));q+=dot(q,q.yzx+33.33);return frac((q.x+q.y)*q.z);}
 float noise(float2 p){float2 i=floor(p),u=frac(p);u=u*u*(3-2*u);
 return lerp(lerp(hash(i),hash(i+float2(1,0)),u.x),lerp(hash(i+float2(0,1)),hash(i+1),u.x),u.y);}
 float fb(float2 p){return .53*noise(p)+.28*noise(p*2.13+6)+.14*noise(p*4.53)+.05*noise(p*9.1);}
 float g(float x){return exp2(-x*x);}
 float ray(float2 p){float2 a=abs(p);return g(length(p)*5)+g((a.x*a.y*120+length(p)*2)/_Width);}
 float4 frag(v2f i):SV_Target {
 float2 p=i.uv*2-1;
 float r=length(p),a=atan2(p.y,p.x+.00001),life=i.col.a,t=(1-life)*_Flow+_Phase;
 float3 b=_Tint.rgb,c=_Core.rgb,col=0;
 if(_Mode<.5){
 float k=saturate(.44+.54*cos(a-.44)+.15*sin(3*a+t*4));
 float d=r-.71;
 float w=.019+pow(k,2)*.151*_Width;
 float arc=g(d/w)*k;
 float inner=g((length(p+float2(.125,.054))-.685)/.015);
 col=b*(arc*1.6+g(d/.21)*k*.55+g(r*1.65)*.55)+c*(g((d-.055)/.021)*k+inner*.53*k+ray(p)*1.7);
 col+=c*g((r-.76)/.009)*saturate(cos(a*2-1+t*5))*.65;
 col*=smoothstep(1,.83,r)*smoothstep(0,.07,life);
 }else if(_Mode<1.5){
 float x=i.uv.x,y=p.y;
 float clock=_Time.y*_Flow*.68+_Phase;
 float env=saturate(sin(x*3.14159));
 float f=sin(x*7.5+clock*1.65)*.39*env;
 float h=sin(x*4.8-1+clock*1.34)*.34*env;
 float line1=y-f*_Warp,line2=y+h*_Warp;
 float w=max(.008*_Width,fwidth(y)*.55);
 float tw=smoothstep(-.25,.9,sin(17*x-clock*3));
 col=c*(g(line1/w)*.82+g(line2/w)*.36+g((line1+.058)/w)*tw*.55);
 col+=b*(g(line1/.085)*.42+g(line2/.15)*.21);
 // Ribs fan out from a shared spine in short groups.
  float offset=_Time.y*_Scroll;
 float2 uv=TRANSFORM_TEX(i.uv,_ScrollTex)+float2(offset,0);
 float3 stream=tex2D(_ScrollTex,uv).rgb;
 float s=frac((x+offset*.48)*2.6+.18);
 float root=y+.13*env;
 float fan=smoothstep(.04,.2,s)*(1-smoothstep(.61,.96,s));
 float height=.055+.65*s;
 float blade=saturate(root/height);
 float pattern=(s-.14*root)/(1+.58*max(root,0))*17;
 float teeth=pow(saturate(.5+.5*cos(6.28318*pattern)),3);
 float sweep=.6+.4*sin(15*s-clock*3);
 col+=_Fan*b*fan*smoothstep(-.07,.025,root)*(1-smoothstep(.12,1,blade))*(.19+teeth*.84)*sweep;
 float2 grid=float2((x+offset*.42)*36,y*3);
 float2 id=floor(grid);
 float rnd=hash(id);
 float2 q=frac(grid)-.17-.66*float2(hash(id+9),hash(id+2));
 q.y*=1.3;
 col+=step(1-_Density,rnd)*g(y*2.65)*(.78+.32*sin(clock*12+rnd*34))*(c*g(length(q)*13)+b*ray(q*1.04)*step(.936,rnd));
  col*=lerp(1,.23+stream.r*1.65+stream.g*.74,_Contrast);
 col+=c*stream.b*g((line1+.025)/.055)*_Contrast;
 col*=saturate(env*2.35)*life;
 }else if(_Mode<3.5){
 // Particle alpha carries remaining lifetime, including during Timeline scrubbing.
 float tide=step(2.5,_Mode);
 float age=saturate(1-life);
 float travel=1-pow(1-age,lerp(5.4,3.9,tide)*_Spread);
 float radius=lerp(.045,.79,travel);
 float2 u=p/max(.0001,r);
 float2 tangent=float2(-u.y,u.x);
 float phase=age*_Flow;
 float lobe=fb(u*3.75+_Phase+float2(phase,-phase)*.68)-.5;
 float roll=sin(11*a+4*lobe-6*phase+5*r);
 float2 dir=u+tangent*_Curl*(.19*lobe+.037*roll+.035*sin(5*a+phase*4));
 // Outward advection with lateral shear, so ridges separate into curling wisps.
 float2 v=dir*(5.6+2.8*r-3.2*phase)+tangent*(.35*roll);
 float eddy=fb(p*5.4-u*phase*2.8+lobe*1.8);
 v+=tangent*(eddy-.5)*2.55*_Curl;
 float smoke=fb(v+lobe*3);
 float fold=fb(dir*8.5+v*1.34-u*phase*3+smoke*2.3+eddy*2.1);
 float lace=fb(dir*34+v*2+fold*3.2-u*phase*9);
 float distortion=(lobe*.31+(smoke-.5)*.24+(fold-.5)*.12+(lace-.5)*.05)*_Warp;
 float d=r-radius+distortion*travel;
 float ridges=smoothstep(.26,.8,fold*.6+smoke*.4+.18*roll);
 float open=smoothstep(.16,.69,smoke*.62+fold*.38+.24*lobe-.57*age*_Breakup);
 float edge=g(d/(.016*_Width+.007));
 float veil=g((d+.078)/.147);
 float rim=g((d+.045+.034*(lace-.5))/.009);
 float fade=pow(life,lerp(2.5,2.65,tide));
 float glow=g(r/(.17+.38*travel));
 float streak=pow(saturate(noise(u*58)*1.01),14)*g((r-.23)/.32)*smoothstep(radius+.23,radius-.02,r);
 float mask=smoothstep(.015,.18,r)*smoothstep(1,.85,r);
 float3 mist=b*(veil*(.25+1.26*ridges)+g(d/.065)*.55+g((d-.074)/.15)*lace*.46);
 float3 lip=c*(edge*(.18+1.15*ridges)+rim*.58*ridges);
 col=(mist+lip)*open*mask*fade*lerp(1.08,.44,tide);
 if(_WaveOnly<.5)col+=b*glow*fade*lerp(.22,.18,tide);
 if(tide<.5 && _WaveOnly<.5){
 float flash=pow(life,1.95)*_Flash;
 float flare=g(p.y/.006)*g(p.x/.54)+g(p.x/.006)*g(p.y/.18)*.53;
 col+=c*(flare+g(r/.048)*2.8+g(r/.16)*.35)*flash;
 col+=lerp(b,c,.38)*streak*mask*fade*.33;
 }else if(tide>.5){
 col+=b*(.042*g(r/.69)+.18*g(r/.32))*fade;
 }
 col*=smoothstep(.99,.77,r)*lerp(smoothstep(-.48,-.25,p.y),1,tide);
 }else if(_Mode<4.5){
 col=(c*smoothstep(.02,-.025,abs(p.x)+abs(p.y*.47)-.37+p.y*.17)+b*g(r*2)*.53)*life;
 }else col=(c*ray(p)+b*g(r*2)*.42)*life;
 float4 maskTex=tex2D(_DetailTex,i.uv);
 return float4(maskTex.rgb*maskTex.a*col*i.col.rgb*_Power,0);
 }
 ENDCG
 }
 }
}
