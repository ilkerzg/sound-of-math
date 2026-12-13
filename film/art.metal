#include <metal_stdlib>
using namespace metal;
constant float PI=3.14159265, TAU=6.28318531;
constant float2 RES=float2(1920,1080);
struct Frame {float t,stage,k,h,pl,vol,n,u,fade,cue,b,na,ng,n1,n2,n3;};
struct Activity {float e[16]; float strip[9*160];};
struct Glyph {float4 bounds,tex,rgba,anim;};
float hash(float v){v=fract(v*.1031);v*=v+33.33;v*=v+v;return fract(v);}
float2 hash2(float2 p){float3 a=fract(float3(p.xyx)*float3(.1031,.1030,.0973)); a+=dot(a,a.yzx+33.33);return fract((a.xx+a.yz)*a.zy);}
float2 rot(float2 p,float a){return float2(cos(a)*p.x-sin(a)*p.y, sin(a)*p.x+cos(a)*p.y);}
float2 polar(float a){return float2(cos(a),sin(a));}
float sq(float a){return a*a;}
constant float3 ice=float3(.045,.61,1.38),lapis=float3(.070,.106,1.15),copper=float3(1.38,.19,.026),sun=float3(1.42,.79,.28),white=float3(.87,.971,1.0);
struct Dot { float3 p,c; float L; };
Dot place(int k,float2 uv,float rnd,float r,constant Frame& f,constant Activity& au){
 float a=uv.x*TAU,v=uv.y,m=v-.5,x=uv.x-.5,t=f.t,h=f.h,j=f.pl,g=f.vol;
 float3 p=0,c=0;float L=1;
 float z=0;
 float glass=au.e[0], vowel=au.e[1], bass=au.e[2], kick=au.e[3], snare=au.e[4];
 float side=au.e[12], hat=au.e[5], room=au.e[11];
 
 if(k==0 || k==6 || k==9){
  float branch=step(.5,v),v1=v;
  if(k==6){v1=fract(2*v);}
  float fan=v1-.5, X=x*2350;
  float cycles=k==0?440.*exp2((f.n-69.)/12.)*.005:1.75;
  float th=(TAU*cycles)*x-1.77*t+2.14*fan+.46*sin(x*7+t+4*fan);
  float th2=23*x+.88*t+3.4*fan;
  float A=(103+41*cos(x*7+1.44*t)+40*j+95*glass+23*au.e[8]);
  if(k==6)A*=.59+.68*(branch>0?vowel:glass);
  if(k==9)A*=.53+room;
  float wave=(sin(th)*.68+.24*cos(th2)+.21*cos(14*x-2.1*t-3.2*fan));
  float Y=wave*A + fan*98*sin(5*x+.64*t)+ 42*sin(6*x+t);
  z=130*cos(th*.55+4*fan)+83*fan;
  if(k==6){
   Y=Y*(.78+.2*h)+60*sin(x*11+t)*sin(7*fan)+32*cos(2.7*t+7*x+fan);
   if(branch>0){Y= -Y+74*sin(9*x+t)+60;z*=-1;}
   p=float3(X,673+Y*.86-540,z); L*=.46+1.14*(branch>0?vowel:glass);
   c=branch>0?mix(sun,copper,.5+.49*sin(9*x-t+6*fan)):mix(ice,lapis,.5+.45*cos(6*x-t+3*fan));
  }else{
   float collapse=k==9?1.-smoothstep(37.,40.7,t):1.;
   Y+=(13*j)*sin(55*x+3*t);
   p=float3(X,176+Y*.77*collapse+(1-collapse)*34,z*collapse);
   c=mix(lapis,ice,.51+.47*sin(5*fan+7*x+.86*t));
   if(k==9)c=mix(copper,sun,.49+.47*sin(4*fan+7*x+t));
   L*=k==9?(.025+1.34*room+.21*collapse):(.5+.77*glass);
  }
  if(v1>.944 || v1<.026)c=mix(c,white,.65);
  L*=.63+.46*cos(11*fan+8*x-t);
 }else if(k==1){
  float phi=acos(1-2*v);
  float rad=(308+93*h+45*kick);
  float3 u=float3(sin(phi)*sin(a),cos(phi),sin(phi)*cos(a));
  float l=sin(5*u.y+sin(6*u.z+1.6*t)+5*u.x-t*.82);
  float rr=rad*(1.+.08*l+.027*sin(u.x*17+u.z*4+t*2.46)+.018*sin(41*(u.z+u.y*.39)+t*4));
  p=u*rr;p.xz=rot(p.xz,.28*t);p.xy=rot(p.xy,.31*sin(t));p.x+=522;p.y-=69;
  c=mix(copper,sun,.5+.47*sin(5*phi+a+t*.83));
  L=(.21+.95*pow(1-abs(p.z/rr),2.1))*(.35+1.3*pow(.5+.5*cos(75*v),4.))*(.7+.3*l);
  L*=.54+.92*kick+.42*h;
  if(rnd>.987){p.xy= (p.xy-float2(522,-69))*(1.26+r*.35)+float2(522,-69);L*=.34;}
 }else if(k==2){
  float w=a+t*.47;
  float b=v*TAU+3*w+sin(w*4+t)*.48;
  float R=294+61*cos(3*w+.62*t)+30*h;
  float rr=120+32*sin(4*w+t)+31*g;
  p=float3((R+rr*cos(b))*cos(w),(R+rr*cos(b))*sin(w),sin(b)*rr+145*sin(3*w+.62*t));
  p.yz=rot(p.yz,.82+.22*sin(t));p.xz=rot(p.xz,.51+.22*cos(t));p.xy=rot(p.xy,.91-.32*t);
  p*=.79+.23*bass-.34*side;
  p.x-=528; p.y-=58;
  c=mix(lapis,ice,.5+.5*cos(b+w));c=mix(c,white,.31*pow(.5+.5*cos(12*w+4*b),6.));
  L=(.45+.74*pow(.5+.5*sin(26*b+13*w),4.))*(.62+.78*bass)*(1.-.52*side);
  if(v>.78){
   float fwd=360.+(v-.78)*561.+h*78+23*cos(4*a+t+v*19);
   p=float3(-528,-58,0)+float3(polar(a)*fwd,30*sin(a+v*8));
   c=mix(copper,sun,r); L*=.034+3.14*kick;
  }
 }else if(k==3 || k==8){
  float b=step(.5,v),l=fract(v*2),d=l-.5;
  float ridge=cos(x*13+t*(b*2.-1.)+d*3)+sin(8*x-1.63*t-d*4)*.57;
  float y=(k==3?416.:445.)+ridge*93+87*d+47*sin(t+7*x+d*7)+h*22;
  p=float3(x*2350,(2*b-1.)*(y*.81)-65.,90*cos(5*x+t+4*d));
  if(k==3){
   float onsetEdge=exp(-14.*f.na);
   p.y+=(2*b-1.)*(sin(84*x+t*8)*26*onsetEdge+18*glass);
  }
  c=mix(ice,lapis,.48+.43*sin(7*x-2*t+5*d));
  if(k==8)c=mix(sun,copper,.49+.42*sin(9*x+2*t+7*d));
  c=mix(c,white,.72*smoothstep(.42,.5,d)); L=.84*(.7+.35*cos(10*d+x*10+t));
  L*=k==3?(.4+1.35*glass):(.45+.68*room+.64*au.e[8]);
 }else if(k==4){
  float v1=v*2.-1.,w=a+.42*t;
  float fm=sin(3.*PI*v1+.3*sin(t*2)+.42*sin(a*3+t));
  float R=(248+fm*(76+32*f.u)+44*cos(3*w+9*v1+t)+53*g)*sqrt(1.-v1*v1);
  p=float3(R*sin(w),v1*473+24*sin(a*2+v*15+t),R*cos(w));
  p.yz=rot(p.yz,.29+.15*sin(t*1.06));p.xy=rot(p.xy,.19*sin(t*.69)+.09);p*=.80+.164*vowel;p.x+=451;p.y-=57;
  c=mix(copper,sun,.47+.44*cos(a*2+v*13+t*.91)); L=(.47+.45*pow(.5+.5*cos(43*PI*v+.55*cos(a)),3.))*(.7+.5*fm);
  c=mix(c,float3(.97,.27,.36),.52*pow(.5+.5*sin(15*v+t),2.));
   L*=.44+1.03*vowel;
 }else if(k==5 || k==7){
  float w=a+t*.23;
  float e=sin(w*5+3*m+1.3*t);
  float rad=(k==5?690.:323.)+m*(k==5?295.:286.)+sin(4*w-t+6*m)*34+e*36+22*sin(w*2+5.15*TAU*f.na+.5)*vowel+31*h;
  if(k==7)rad+=sin(a*2+3*t+v*7)*46;
  p=float3(cos(w)*rad,sin(w)*rad,98*cos(7*m+w*3-t)+133*sin(w*3+3*m+t));
  if(k==5){
    p.x*=1.51;p.y*=.69;p.xy=rot(p.xy,.135*sin(t));
    p.y-=61; c=mix(sun,copper,.47+.36*cos(w*3+t+5*m));L=.42+.93*vowel;
  }else{
    bool right=v>=.5;
    float energy=right?au.e[10]:au.e[9],local=fract(v*2);
    float radius=205+135*(local-.5)+energy*66+38*sin(3*a+t+3*local);
    p=float3(radius*polar(a-t*.51),66*cos(3*a+t+4*local));
    p.yz=rot(p.yz,right?.41:-.41);p.xy=rot(p.xy,right?.34:-.34);
    p.xy+=right?float2(-425,47):float2(-662,-194);
    c=right?mix(lapis,float3(.61,.45,1.),local):mix(ice,float3(.1,.97,1.),local);
    L=(.34+1.49*pow(.5+.5*sin(37*local+.8*cos(w*2+t)),6.))*(.28+energy);
  }
  c=mix(c,white,.55*pow(.5+.5*cos(w*5+v*9-t),8.));
 }
 return Dot{p,c,L};
}
struct PointV { float4 position [[position]]; float size [[point_size]]; half4 rgba;};
vertex PointV dots(uint id [[vertex_id]], constant Frame& f [[buffer(0)]],constant Activity& au [[buffer(1)]]){
 float2 fr=hash2(float2(id%971,id/971)+.53),uv=float2(((id%1536)+fr.x*.76)/1536.,((id/1536)+.5)/256.);
 float2 rnd=hash2(fr*437.41);float h=fr.x, r=fr.y;
 int idx=int(f.stage);float k=f.k,t=f.t;
 Dot d=place(idx,uv,h,r,f,au);
 float tr=sin(PI*k),tw=tr*tr;
 if(k>0){
  Dot b=place(idx+1,uv,h,r,f,au);
  float a=saturate(k+tw*(.32*(uv.y-.5)+.18*sin(uv.x*12.56+t*1.73)));
  float3 diff=b.p-d.p;
  d.p=mix(d.p,b.p,a);d.c=mix(d.c,b.c,a);d.L=mix(d.L,b.L,a);
  float spin=idx%2==0?1.:-1.;
  d.p.xy+=tw*float2(diff.y,-diff.x)*(.26+.12*h)*spin;
  d.p.xy=rot(d.p.xy,tw*(.29+.03*r)*spin);d.p.z+=tw*(r-.32)*335.;
  d.p.xy+=tw*float2(180.*sin(uv.y*6.28+t),88.*sin(uv.x*6.28-t)); d.L*=1.-.34*tw;
 }
 float halo=(h>.83?1.:0.)*pow(r,3);
 if(id/1536 % 21==3){d.L*=2.98;d.c+=float3(.16,.13,.12);halo*=.02;}
 d.p+=float3(fr.x-.5,rnd-.5)*3.5+float3(rnd-.5,sin(r*42.))*halo*(88.+au.e[4]*206.);
 if(h>.947){ d.L*=.68+au.e[5]*2.38; }
 d.p.z+=70*sin(t*.9+uv.x*TAU)+67*tw;
 float focus=abs(d.p.z-44.)/390.;
 if(h>.973){ d.p+=float3(rnd-.5,r-.5)*697.;focus+=r*.46; }
 float perspective=1960./max(920.,1960.-d.p.z);
 float2 pos=d.p.xy*perspective;
 float size=1.08+1.38*sq(r)+4.4*sq(focus)+1.74*tw;
 float L=(.22+pow(h,4.)*2.77)*d.L*(.64+.35*f.vol+.126*f.pl+.12*f.h);
 if(h>.973)L*=.21;
 L*=(.7+pow(r,6.)*2.1)/max(1.,sq(size)*.72);
 if(h>.991 && r>.75){size+=3;L*=1.85;}
 if(id<3800){
  pos=(rnd-.5)*float2(2110,1170)+float2(32*sin(t*.43+19*h),42*cos(t*.33+11*r));size=1.28+4.*pow(h,6.);
  L=(.031+.21*au.e[5]+.095*au.e[7])*pow(r,2.)*(.64+.36*sin(t*1.4+86*h));d.c=mix(d.c,white,.24);
 }
 return PointV{float4(pos/float2(960,-540),.0,1),size,half4(half3(d.c*L),1.h)};
}
fragment half4 pixels(PointV v [[stage_in]],float2 uv [[point_coord]]){
 half2 q=half2(uv*2-1);half l=half(saturate(1.h-dot(q,q)));return v.rgba*l*l;
}
struct TV{float4 position [[position]];float2 uv;float4 col;float2 shift;};
vertex TV letters(uint id [[vertex_id]],constant Glyph* gs [[buffer(0)]]){
 Glyph g=gs[id/6];float2 a[6]={float2(0,0),float2(0,1),float2(1,0),float2(1,0),float2(0,1),float2(1,1)};
 float2 u=a[id%6],pos=g.bounds.xy+rot((u-.5)*g.bounds.zw,g.anim.x);
 float2 shift=float2(.0017,.0004)*g.anim.y;
 return TV{float4(pos/float2(960,-540)+float2(-1,1),0,1),(g.tex.xy+u*g.tex.zw)/4096.,g.rgba,shift};
}
constexpr sampler lin(coord::normalized,address::clamp_to_edge,filter::linear);
fragment half4 ink(TV g [[stage_in]],texture2d<half> atlas [[texture(0)]]){
 half alpha=atlas.sample(lin,g.uv).r;
 half3 rgb=half3(atlas.sample(lin,g.uv+g.shift).r,alpha,atlas.sample(lin,g.uv-g.shift).r);
 return half4(rgb*half3(g.col.rgb)*half(g.col.w),half(g.col.w)*alpha);
}
kernel void blur(texture2d<half,access::sample> a [[texture(0)]],texture2d<half,access::write> dst [[texture(1)]],uint2 id [[thread_position_in_grid]]){
 float2 u=(float2(id)+.5)/float2(dst.get_width(),dst.get_height()), d=.764/float2(dst.get_width(),dst.get_height());
 half4 b=a.sample(lin,u)*.32h;
 b+=(a.sample(lin,u+d)+a.sample(lin,u-d)+a.sample(lin,u+float2(d.x,-d.y))+a.sample(lin,u+float2(-d.x,d.y)))*.17h;
 dst.write(b,id);
}
vertex float4 flat(uint id [[vertex_id]]){
 return float4(float2((id<<1)&2,id&2)*2-1,0,1);
}

float keepText(int stage,float2 p){
 float4 zone[10]={
 float4(960,320,517,232),float4(602,520,447,249),float4(1322,560,476,275),float4(960,516,656,188),
 float4(565,540,369,295),float4(960,463,600,188),float4(960,306,695,179),float4(1273,505,540,221),float4(960,507,826,163),float4(960,461,696,200)};
 float4 v=zone[min(9,stage)];
 float dist=length(max(abs(p-v.xy)-v.zw,float2(0.)));
 return .32+.68*smoothstep(0.,158.,dist);
}
fragment half4 photo(float4 position [[position]],constant Frame& f [[buffer(0)]],constant Activity& au [[buffer(1)]],
texture2d<half> src [[texture(0)]],texture2d<half> a [[texture(1)]],texture2d<half> b [[texture(2)]],texture2d<half> c [[texture(3)]],texture2d<half> d [[texture(4)]],texture2d<half> e [[texture(5)]],texture2d<half> mask [[texture(6)]]){
 float2 u=position.xy/RES,p=u-.5;
 float v=1.-dot(p,p)*1.29;
 float tr=sq(sin(PI*f.k));
 float2 dd=p*(.0009+.014*tr);
 float3 orig=float3(src.sample(lin,u).rgb);
 orig.rb=float2(src.sample(lin,u+dd).r,src.sample(lin,u-dd).b);
 float3 b1=float3(a.sample(lin,u).rgb),b2=float3(b.sample(lin,u).rgb),b3=float3(c.sample(lin,u).rgb),b4=float3(d.sample(lin,u).rgb),b5=float3(e.sample(lin,u).rgb);
 float3 glow=orig*1.02+b1*.52+b2*.31+b3*.23+b4*.26+b5*.29;
 float3 color=glow*(.9+.18*v)*1.74;
 float3 result=1.-exp(-color);
 float3 bg=float3(.008,.012,.022)+v*float3(.013,.016,.024);
 bg+=float3(.014,.019,.027)*sin(u.x*5.+u.y*3.+f.t*.3)*.36;
 float2 noise=hash2(floor(position.xy)+13.6*fract(f.t*7.768));
 result=pow(max(float3(0),result),float3(.67));
 result*=1.+.15*tr;
 result*=mix(keepText(int(f.stage),position.xy),keepText(int(f.stage)+1,position.xy),f.k);
 result+=bg+float3((noise.x+noise.y-1)*.029);
 float y=position.y;
 result*=1.-.923*smoothstep(821.,950.,y);
 if(y>=903. && y<990.){
   float3 palette[9]={float3(.24,.79,1.),float3(1.,.52,.25),float3(.69,.56,1.),float3(.35,.55,1.),float3(1.,.7,.32),
   float3(1.,.45,.41),float3(.98,.9,.67),float3(.26,.88,.94),float3(.56,.65,1.)};
   int i=clamp(int((position.x-69.)/198.),0,8);
   float xx=position.x-(168.+198.*i)+80.;
   if(xx>0.&&xx<160.){
     int at=int(xx);
     float note=au.strip[i*160+at];
     float center=abs(y-950.);
     float amp=note*34.;
     float ink=1.-smoothstep(amp+.35,amp+1.36,center);
     float dim=.26+.74*sqrt(xx/160.);
     float strength=(.38+.60*smoothstep(0.,.06,note))*ink;
     result+=palette[i]*dim*(strength+.13*exp(-center*.071)*note);
   }
 }
 half4 tx=mask.sample(lin,u);
 result=result*(1.-tx.a)+float3(tx.rgb);
 return half4(half3(result*smoothstep(.0,.32,f.fade)),1);
}
