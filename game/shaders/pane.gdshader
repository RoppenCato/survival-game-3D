shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
/* a scraped skin hung in a window at night with the hearth behind it (src/lights.gd): brightest low down, where the fire is, darker at the edges, thick and thin in it, a seam across; it comes with the dusk and goes with the morning */
#include "res://shaders/common.gdshaderinc"
varying vec3 vW; varying flat float k; varying flat float early; /* how early of an evening it is lit, 0 to 1 */ varying flat vec2 big; /* how broad and how high it is, in metres */
void vertex(){ big=vec2(length(MODEL_MATRIX[0].xyz)*.94,length(MODEL_MATRIX[1].xyz)*.78); vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; vec3 o=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz; k=fract(o.x*.377+o.z*.713); early=INSTANCE_CUSTOM.x; }
void fragment(){ float from=.003+.30*pow(1.-early,1.8), on=smoothstep(from,from*1.25+.009,uNight); /* Lights.dusk() is the same sum. A lamp is lit behind it and it warms, it is not sieved in: the opening was as dark as an unlit skin */ if(on<=.02||uCvK.x>0.||!FRONT_FACING&&fract(52.9829189*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))))>=on) discard;
  vec2 q=UV, b=min(q,1.-q); float bar=0., rim=0., tone=1., n=texture(uN,q*vec2(.31,.23)+k*7.).r*.6+texture(uN,q*vec2(.9,.7)+k*3.).g*.4, r=length((q-vec2(.5+.25*(k-.5),.72))*vec2(1.,.85));
  float beat=.93+.07*sin(uTime*7.1+k*40.)*sin(uTime*4.3+k*17.)+.03*sin(uTime*17.+k*9.), seam=1.-.30*(1.-smoothstep(.0,.014,abs(q.y-.40-.05*sin(q.x*5.+k*6.))));
  /* no skin spans a shop's opening: by night it is closed with a lattice, an upright every 40 cm and a rail across, a skin of its own in each square; the hearth is behind all of them */
  if(big.x>1.2){ vec2 m=q*big, c=vec2(big.x/floor(big.x/.40+.5),big.y*.5), i=floor(m/c), g=fract(m/c), d=min(g,1.-g)*c, f=max(fwidth(m),vec2(.0005)), on2=1.-smoothstep(vec2(.024,.028)-f*.7,vec2(.024,.028)+f*.7,d), lit=1.-smoothstep(vec2(.006),vec2(.006)+f,abs(d-vec2(.021,.025)));
    float h=fract(sin(dot(i,vec2(12.9898,78.233))+k*43.)*43758.5453); bar=max(on2.x,on2.y); rim=max(lit.x*on2.x*(1.-on2.y),lit.y*on2.y*(1.-on2.x)); b=min(g,1.-g); tone=.84+.30*h; seam=1.-.22*(1.-smoothstep(0.,.02,abs(g.y-.3-.45*h-.05*sin(g.x*4.+h*20.))))*step(.45,h); }
  float edge=smoothstep(0.,.11,min(b.x*1.2,b.y)+(n-.5)*.05), l=(1.-smoothstep(.05,.85,r)*.62)*(.72+.56*n)*mix(.55,1.,edge)*seam*beat*tone;
  vec3 c=mix(vec3(.42,.105,.018),vec3(1.05,.52,.15),smoothstep(.22,.92,l));
  if(!FRONT_FACING){ c=vec3(.055,.078,.130)*(.6+.7*n); l=mix(.55,1.,edge)*seam; }   /* from within it is the night that shows through, not the hearth */
  if(FRONT_FACING) c*=on*on*(1.+.5*(1.-uNight));      /* while there is still light in the sky the eye is set for that: a window as bright as at midnight looked unlit */
  c*=l; c=mix(c,mix(vec3(.030,.020,.014),vec3(.26,.105,.032)*on*(FRONT_FACING?1.:.0),rim*.7),bar);
  ALBEDO=c; FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
