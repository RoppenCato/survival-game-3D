/* A square sail of wool (src/vessel.gd). The mesh is a plain net, UV across and down; everything else is made here: how broad and deep it is, how it fills, how it shivers when the wind is
   not in it, its two colours and its pattern, the seams between its cloths, the rope along its edge and the rows of points it is reefed by. The two lower corners never belly: the sheets hold them,
   and vessel.gd works out the same place for them (corner()). */
#include "res://shaders/common.gdshaderinc"
uniform vec4 cut = vec4(2.7,2.9,4.2,.2);   /* half its breadth at the yard, at its foot, how deep it is, how much the yard's ends hang */
uniform float hung = 1.; uniform float full = 1.; uniform float shiver = 0.; uniform float beat = 0.; uniform int pat = 1; uniform vec3 ca : source_color = vec3(.59,.22,.17); uniform vec3 cb : source_color = vec3(.85,.80,.69);
uniform float cloths = 9.;
varying vec3 vW; varying vec3 vWN; varying vec2 vQ;
#ifdef FLAG
uniform float blow = 1.;                    /* how hard the wind takes it: it hangs in a calm */
/* the streamer at the masthead: x along it, down the wind; y across, narrowing to its tail */
vec3 at(vec2 q){ float l=cut.x*q.x, k=clamp(blow,.15,1.3), d=(1.-k*.72)*1.15, h=cut.y*(1.-.62*q.x)*(q.y-.5); float w=sin(q.x*7.-beat*6.5)*.16*q.x*cut.x*.42+sin(q.x*15.-beat*11.)*.05*q.x*cut.x*.4; return vec3(w,-l*sin(d*min(1.,.3+q.x))+h+w*.25,l*cos(d*min(1.,.3+q.x))); }
#else
vec3 at(vec2 q){ float x=q.x*2.-1., v=max(q.y,.0001), w=mix(cut.x,cut.y,v), e=1.-pow(min(abs(x),1.02)+.0001,2.6), up=cut.w*x*x*(1.-v);
  float belly=sin(3.1416*.86*pow(v,.72))*(.30+.70*e)*mix(e,1.,.42*(1.-v)*v*4.), z=cut.z*.27*belly*full*(.35+.65*hung);
  float r=sin(v*11.-beat*7.+x*2.3)*.55+sin(v*19.-beat*11.3+x*5.1)*.3+sin(x*9.+beat*8.1)*.25; z+=r*shiver*.085*cut.z*.24*v*(1.2-v*.55*abs(x));
  z+=.016*sin(q.x*cloths*6.2832)*(1.-.5*full);          /* the seams draw in a little */
  float y=-cut.z*v*hung*(1.-.045*full*belly)-up+v*v*.055*cut.z*e*hung*full; /* the foot is cut in a hollow between its corners */
  return vec3(x*w*(1.-.05*full*belly),y,z); }
#endif
void vertex(){ vec2 q=UV; vec2 h=vec2(.012,0.); vec3 p=at(q), a=at(q+h.xy)-at(q-h.xy), b=at(q+h.yx)-at(q-h.yx); VERTEX=p; NORMAL=normalize(cross(b,a)); vQ=q; vW=(MODEL_MATRIX*vec4(p,1.)).xyz; vWN=normalize(MODEL_NORMAL_MATRIX*NORMAL); }
float line(float x,float w){ float f=fwidth(x); return 1.-smoothstep(w-f*.5,w+f,abs(x)); }
float pick(vec2 m,vec2 s){ /* 0 the first colour, 1 the second: m in metres from the middle of the head, s its size */
  if(pat==1){ float n=6., k=(m.x/s.x*.5+.5)*n; float t=abs(fract(k*.5)*2.-1.), f=fwidth(k)+.001; return smoothstep(.5-f,.5+f,t); }
  if(pat==2){ vec2 k=vec2((m.x/s.x*.5+.5)*3.,m.y/s.x*1.5); vec2 t=abs(fract(k)*2.-1.), f=(fwidth(k)*2.+.001); vec2 g=smoothstep(vec2(.5)-f,vec2(.5)+f,t); return g.x*(1.-g.y)+g.y*(1.-g.x); }
  if(pat==3){ float o=min(s.x-abs(m.x),min(m.y,s.y-m.y))/s.x, f=fwidth(o)+.0005; return smoothstep(.10-f,.10+f,o)*(1.-smoothstep(.24-f,.24+f,o)); }
  if(pat==4){ vec2 k=vec2(m.x/s.x*2.,m.y/s.x*1.45); float d=min(abs(fract(k.x+k.y)-.5),abs(fract(k.x-k.y)-.5)), f=fwidth(k.x+k.y)+.0005; return 1.-smoothstep(.10-f,.10+f,.5-max(abs(fract(k.x+k.y)-.5),abs(fract(k.x-k.y)-.5))); }
  if(pat==5){ vec2 q=m-vec2(0.,s.y*.47); float R=min(s.x,s.y*.5)*.64, r=length(q)/R, a=min(abs(q.x),abs(q.y))/R, f=fwidth(r)+.0005;      /* the wheel of the sun */
    float ring=smoothstep(.76-f,.76+f,r)*(1.-smoothstep(1.-f,1.+f,r)), spoke=(1.-smoothstep(.10-f,.10+f,a))*(1.-smoothstep(.80,.84,r)); return max(ring,spoke); }
  return 0.; }
void fragment(){ float w=mix(cut.x,cut.y,vQ.y); vec2 m=vec2((vQ.x*2.-1.)*w,vQ.y*cut.z), s=vec2(w,cut.z); vec3 c=lin(mix(ca,cb,pick(m,s)));
#ifdef FLAG
  c=lin(vQ.x>.52?cb:ca); float g2=0.;
#else
  float d=-VERTEX.z, near=1.-smoothstep(8.,30.,d), g=texture(uN,m*vec2(.16,.11)+.3).r, g2=texture(uN,m*vec2(1.3,.7)).b; c*=.86+.30*g+.14*(g2-.5);
  float weave=sin(m.x*420.)*sin(m.y*420.)*(1.-smoothstep(1.2,3.5,d)); c*=1.+.05*weave;
  float k=(vQ.x*cloths); float seam=abs(fract(k+.5)-.5)/cloths*2.*w; c*=1.-.24*line(seam,.012)*(.35+.65*near);
  for(int i=0;i<2;i++){ float h=cut.z*(i==0?.60:.79), y=m.y-h; c*=1.-.20*line(y,.022); float a=abs(fract(k*2.)-.5)/(cloths*2.)*2.*w; vec2 q=vec2(a,y-.13); float pt=(1.-smoothstep(.008,.016+fwidth(a)*.7,abs(q.x)))*(1.-smoothstep(.11,.14,abs(q.y))); c=mix(c,vec3(.33,.27,.17),pt*.5*(.25+.75*near)); }
  float o=min(w-abs(m.x),min(m.y,cut.z-m.y)); c=mix(c,vec3(.27,.21,.13)*(.8+.4*g2),1.-smoothstep(.030,.040+fwidth(o),o)); c*=1.-.14*(1.-smoothstep(.04,.18,o));
  c*=.90+.10*smoothstep(0.,.10,vQ.y);
#endif
  vec3 wn=normalize(vWN); if(!FRONT_FACING) wn=-wn; float op=weatherOn(c,vW,wn,.22,.0);
  NORMAL=normalize((VIEW_MATRIX*vec4(wn,0.)).xyz); ALBEDO=c; ROUGHNESS=1.; EMISSION=onBoard(skyAt(c,vW,wn),c,NORMAL,CAMERA_VISIBLE_LAYERS); FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
void light(){ if(!LIGHT_IS_DIRECTIONAL){ DIFFUSE_LIGHT+=lampAt(LIGHT_COLOR,ATTENUATION,dot(NORMAL,LIGHT),SPECULAR_AMOUNT,vW,(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz); }
  else { vec3 so, s=sunIn(vW,ATTENUATION,so)/PI; float l=dot(NORMAL,LIGHT); DIFFUSE_LIGHT+=s*toon(l)+so/PI; /* the sun behind it glows through the wool */ DIFFUSE_LIGHT+=s*vec3(1.05,.92,.72)*.42*smoothstep(.02,.55,-l); } }
