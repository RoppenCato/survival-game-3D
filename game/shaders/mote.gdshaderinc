/* What hangs in the air: DUST dust and pollen, and now and then a seed on its tuft; only seen where the sun reaches it. MIDGE midges that dance in one place in the low light. */
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/seed.gdshaderinc"
uniform float uK=0.; uniform vec3 uGone; uniform vec4 uC[3];
varying float a; varying vec2 q; varying vec3 vW; varying float vT;
void vertex(){ vec4 seed=seedOf(INSTANCE_ID,SEED); q=VERTEX.xy; vec3 c;
#ifdef DUST
  const vec3 B=vec3(22.,8.,22.); c=mod(seed.xyz*B+uGone-uEye+B*.5,B)-B*.5+uEye; c+=vec3(sin(uTime*(.3+seed.w)+seed.y*40.),.6*sin(uTime*(.4+seed.x)+seed.z*30.),cos(uTime*(.25+seed.z)+seed.x*50.))*.30; vec3 v=c-uEye; float d=length(v), f=pow(max(dot(v/d,uSunD),0.),3.); vT=step(.955,seed.w);
  a=(.16+.84*f)*smoothstep(.6,1.8,d)*(1.-smoothstep(7.,10.8,d))*mix(.55+.45*sin(uTime*(1.+seed.w*2.)+seed.x*60.),1.3,vT)*uK; vec4 e=VIEW_MATRIX*vec4(c,1.); e.xy+=VERTEX.xy*mix((.0045+.0075*seed.w*seed.w)*(1.+d*.10),.020,vT); VERTEX=e.xyz;
#else
  int i=int(floor(seed.w*2.999)); vec4 C=uC[i]; float t=uTime*(2.2+2.5*seed.x); vec3 o=vec3(sin(t*1.3+seed.y*90.)+.5*sin(t*3.1+seed.z*50.),sin(t*2.1+seed.z*70.)*1.5+.6*sin(uTime*.8),cos(t*1.7+seed.x*80.)+.5*cos(t*2.7+seed.y*60.))*.33*(.35+seed.y); c=C.xyz+o; vec4 e=VIEW_MATRIX*vec4(c,1.); a=C.w; vT=pow(max(dot(normalize(C.xyz-uEye),uSunD),0.),2.); e.xy+=VERTEX.xy*(.0065+.0007*length(e.xyz)); VERTEX=e.xyz;
#endif
  vW=c; NORMAL=vec3(0.,0.,1.); }
void fragment(){ FOG=vec4(0.); ALBEDO=vec3(1.); float r=length(q);
#ifdef DUST
  float k=1.-smoothstep(.35,1.,r); if(vT>.5){ float h=atan(q.y,q.x); k=(1.-smoothstep(.10,.16,r))+(1.-smoothstep(.0,.35,abs(sin(h*4.5))))*(1.-smoothstep(.7,1.,r))*.8; } ALPHA=clamp(a*k,0.,1.); ALBEDO=mix(vec3(1.,.95,.80),uSunC,.35);
#else
  ALBEDO=mix(vec3(.05,.04,.03),uSunC*.9,vT); EMISSION=ALBEDO*.35; ALPHA=clamp(a*(.45+.4*vT)*(1.-smoothstep(.4,1.,r)),0.,1.);
#endif
}
void light(){
#ifdef DUST
  DIFFUSE_LIGHT+=vec3(ATTENUATION);
#else
  DIFFUSE_LIGHT+=vec3(ATTENUATION*.65);
#endif
}
