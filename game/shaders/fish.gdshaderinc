/* The fish (src/fish_shape.gd makes their bodies). CUSTOM0: its colour, and in the fourth how much it shines as silver. They have no bones: a wave goes back along the body to the tail, faster and wider as it swims harder.
   SCHOOL: many of one kind in the water, their twelve numbers no transform: A where it is and how long; B its yaw, nose down, bank, where in the tail's beat it is; C how hard it beats, how far its body is bent aside, how
   deep the water is there (under nought: a lake, which stands still), how far off the shore: it rides on the sea's waves by itself. Without it: one fish in his hands, set where it is as any other thing; `beats` is its own.
   WAVE how much of a wave lies along it; FLAT a flounder: the wave goes up and down */
#include "res://shaders/common.gdshaderinc"
#ifdef SCHOOL
#include "res://shaders/waves.gdshaderinc"
#endif
#ifndef WAVE
#define WAVE 4.2
#endif
varying vec3 vC; varying vec3 vW; varying vec3 vWN; varying float vS;
#ifndef SCHOOL
instance uniform vec3 beats = vec3(0.); /* how hard, how fast, how far it hangs bent */
#endif
vec3 yawed(vec3 p,float a){ float c=cos(a), s=sin(a); return vec3(p.x*c+p.z*s,p.y,-p.x*s+p.z*c); }
vec3 nosed(vec3 p,float a){ float c=cos(a), s=sin(a); return vec3(p.x,p.y*c-p.z*s,p.y*s+p.z*c); }
vec3 banked(vec3 p,float a){ float c=cos(a), s=sin(a); return vec3(p.x*c-p.y*s,p.x*s+p.y*c,p.z); }
vec3 swims(vec3 p,float ph,float k,float bend){ float s=clamp(.5-p.z,0.,1.), a=sin(ph-s*WAVE)*(.030+.125*s*s)*k+bend*(s-.35)*(s-.35)*.55;
#ifdef FLAT
  p.y+=a*.75;
#else
  p.x+=a;
#endif
  return p; }
void vertex(){ vec3 p=VERTEX, n=NORMAL; vC=lin(CUSTOM0.rgb); vS=CUSTOM0.a;
#ifdef SCHOOL
  mat4 m=transpose(MODEL_MATRIX); vec4 A=m[0], B=m[1], C=m[2]; p=swims(p,B.w,C.x,C.y); 
  p=yawed(nosed(banked(p*A.w,B.z),B.y),B.x); n=yawed(nosed(banked(n,B.z),B.y),B.x); p+=A.xyz; p.y+=level(A.xz,C.z,C.z<0.?99.:C.w,uTime);
#else
  p=swims(p,uTime*beats.y,beats.x,beats.z); p=(MODEL_MATRIX*vec4(p,1.)).xyz; n=normalize(mat3(MODEL_MATRIX)*n);
#endif
  vW=p; vWN=n; VERTEX=(VIEW_MATRIX*vec4(p,1.)).xyz; NORMAL=mat3(VIEW_MATRIX)*n; }
void fragment(){ vec3 c=vC, n=normalize(vWN); if(!FRONT_FACING) n=-n; NORMAL=normalize((VIEW_MATRIX*vec4(n,0.)).xyz); ALBEDO=c; ROUGHNESS=INK;
  float f=1.-abs(dot(VIEW,NORMAL)); EMISSION=roofed(skyLight(c,n),roomAt(vW,n).x);
#ifndef SCHOOL
  /* wet out of the water: the sky lies along its back, and on its silver side the light runs as it turns */ vec3 r=reflect(-normalize(CAMERA_POSITION_WORLD-vW),n); EMISSION+=uHor*(f*f*(.22+.30*vS)+vS*.16*smoothstep(-.2,.9,r.y)); EMISSION+=uSunC*uSunI*(.10+.55*vS)*pow(max(dot(r,uSunD),0.),24.)*(1.-uNight);
#endif
  FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
void light(){
  if(!LIGHT_IS_DIRECTIONAL){ DIFFUSE_LIGHT+=lampAt(LIGHT_COLOR,ATTENUATION,dot(NORMAL,LIGHT),SPECULAR_AMOUNT,vW,(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz); } else {
  vec3 so, s=sunIn(vW,ATTENUATION,so)/PI; DIFFUSE_LIGHT+=s*toon(dot(NORMAL,LIGHT))+so/PI; } }
