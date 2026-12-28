shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
/* a scraped skin hung in a window at night with the hearth behind it (src/lights.gd): brightest low down, where the fire is, darker at the edges, thick and thin in it, a seam across; it comes with the dusk and goes with the morning */
#include "res://shaders/common.gdshaderinc"
varying vec3 vW; varying flat float k;
void vertex(){ vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; vec3 o=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz; k=fract(o.x*.377+o.z*.713); }
void fragment(){ float on=smoothstep(.10,.42,uNight); if(on<=0.||uCvK.x>0.||fract(52.9829189*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))))>=on) discard;
  vec2 q=UV; float n=texture(uN,q*vec2(.31,.23)+k*7.).r*.6+texture(uN,q*vec2(.9,.7)+k*3.).g*.4, r=length((q-vec2(.5+.25*(k-.5),.72))*vec2(1.,.85));
  float beat=.93+.07*sin(uTime*7.1+k*40.)*sin(uTime*4.3+k*17.)+.03*sin(uTime*17.+k*9.), seam=1.-.30*(1.-smoothstep(.0,.014,abs(q.y-.40-.05*sin(q.x*5.+k*6.))));
  vec2 b=min(q,1.-q); float edge=smoothstep(0.,.11,min(b.x*1.2,b.y)+(n-.5)*.05), l=(1.-smoothstep(.05,.85,r)*.62)*(.72+.56*n)*mix(.55,1.,edge)*seam*beat;
  vec3 c=mix(vec3(.42,.105,.018),vec3(1.05,.52,.15),smoothstep(.22,.92,l));
  if(!FRONT_FACING){ c=vec3(.055,.078,.130)*(.6+.7*n); l=mix(.55,1.,edge)*seam; }   /* from within it is the night that shows through, not the hearth */
  ALBEDO=c*l; FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
