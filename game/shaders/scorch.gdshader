/* Turf that lightning has struck (src/bolt.gd): black and torn in the middle, thin fingers out from it, embers in the roots that go out one by one. It is gone from the ground after some minutes */
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
instance uniform float age = 0.;
instance uniform float own = 0.;
varying vec3 vW;
void vertex(){ vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; vec4 p=MODELVIEW_MATRIX*vec4(VERTEX,1.); p.xyz*=1.-.0022; POSITION=PROJECTION_MATRIX*p; }
void fragment(){
  vec2 q=UV*2.-1.; q=UV; float r=length(q), a=atan(q.y,q.x); if(r>1.) discard;
  float n=texture(uN,q*.33+own).r, n2=texture(uN,q*1.1+own*1.7).g, n3=texture(uN,q*3.1+own).b;
  /* the fingers: ways that wander outward, thinner the further off */
  float f=0.; for(int i=0;i<9;i++){ float fi=float(i), aa=fi*.698+sin(fi*7.3+own)*.42, wob=(texture(uN,vec2(r*.42+fi*.13,own*.31+fi*.07)).r-.5)*1.25*r; float da=abs(mod(a-aa-wob+3.14159,6.28318)-3.14159)*r; float len=.42+.55*fract(sin(fi*12.9+own)*43758.5); f=max(f,(1.-smoothstep(.010,.034*(1.-r/len*.7),da))*(1.-smoothstep(len-.12,len,r))); }
  float mid=1.-smoothstep(.16,.34,r+(n-.5)*.34+(n2-.5)*.12), black=max(mid,f*.85*(1.-smoothstep(.6,1.,r)));
  float gone=1.-smoothstep(110.,150.,age); black*=gone*(1.-.75*uWx.y*smoothstep(10.,60.,age)); if(black<.02) discard;
  vec3 col=mix(vec3(.030,.026,.024),vec3(.085,.078,.074),smoothstep(.45,.66,n3)); vec3 l=skyLight(col,vec3(0.,1.,0.))+sunAt(vW.xz)*col*.25;
  float ember=smoothstep(.50,.72,n2*.55+n3*.45+.16*sin(uTime*1.3+n*20.)*.5)*black*exp(-age*.13)*(1.-.5*uWx.w); l+=vec3(1.5,.34,.05)*ember*1.1;
  ALBEDO=l; ALPHA=black*.94; FOG=fogAt(vW,CAMERA_POSITION_WORLD);
}
