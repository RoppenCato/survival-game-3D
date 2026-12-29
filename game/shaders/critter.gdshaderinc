/* The small beasts of the open land (tools/sculpt/critters.py, src/critters.gd). They have no bones: the fourth number of a point's colour says what moves it. .05 to .45 a leg, and when it steps; .5 to 1 a tail or
   a wing, the further out the more. The twelve numbers of each one's transform are not a transform: A where it is and how large; B its yaw, nose down, bank, its legs' clock; C how much it goes, how far its hind legs
   are stretched or its tail raised, how light it is, a number of its own.
   HIP how high its legs begin; STEP how far they reach; ASIDE it goes sideways; TAIL how far the tail swings; WING its wings beat; LEAP the hind legs of a grasshopper; GLOW none of that: a point of light. */
#include "res://shaders/common.gdshaderinc"
varying vec3 vC; varying vec3 vW; varying vec3 vWN; varying vec2 vQ;
vec3 yawed(vec3 p,float a){ float c=cos(a), s=sin(a); return vec3(p.x*c+p.z*s,p.y,-p.x*s+p.z*c); }
vec3 nosed(vec3 p,float a){ float c=cos(a), s=sin(a); return vec3(p.x,p.y*c-p.z*s,p.y*s+p.z*c); }
vec3 banked(vec3 p,float a){ float c=cos(a), s=sin(a); return vec3(p.x*c-p.y*s,p.x*s+p.y*c,p.z); }
void vertex(){ mat4 m=transpose(MODEL_MATRIX); vec4 A=m[0], B=m[1], C=m[2]; vec3 p=VERTEX, n=NORMAL; vQ=vec2(0.);
#ifdef GLOW
  vQ=VERTEX.xy; vC=vec3(C.x); vW=A.xyz; vWN=vec3(0.,1.,0.); vec4 e=VIEW_MATRIX*vec4(A.xyz,1.); e.xy+=VERTEX.xy*A.w; VERTEX=e.xyz; NORMAL=vec3(0.,0.,1.);
#else
  float a=CUSTOM0.a;
#ifdef HIP
  if(a>.03&&a<.47){ float ph=B.w+(a-.10)/.08*PI, k=C.x*(1.-smoothstep(0.,HIP,VERTEX.y));
#ifdef ASIDE
    p.x+=sin(ph)*STEP*k;
#else
    p.z+=sin(ph)*STEP*k;
#endif
    p.y+=max(0.,cos(ph))*STEP*.45*k; }
  p.y+=abs(sin(B.w))*STEP*.22*C.x;
#endif
#ifdef LEAP
  if(a>.08&&a<.12){ float k=smoothstep(.0,.016,abs(VERTEX.y-.0145)+.004)*C.y; p.z-=k*.016; p.y-=k*.004; }
#endif
#ifdef TAIL
  if(a>=.49){ float k=(a-.5)*2.; p.x+=sin(uTime*7.+C.w*40.-k*2.6)*k*TAIL*(.25+C.x*.75); p.y+=C.y*k*k; }
#endif
#ifdef WING
  if(a>=.49){ float b=sin(uTime*171.+C.w*40.); p.y+=abs(p.x)*b*.9; }
#endif
  vC=lin(CUSTOM0.rgb)*C.z; p=yawed(nosed(banked(p*A.w,B.z),B.y),B.x); n=yawed(nosed(banked(n,B.z),B.y),B.x);
  vec3 q=A.xyz+p; vW=q; vWN=n; VERTEX=(VIEW_MATRIX*vec4(q,1.)).xyz; NORMAL=mat3(VIEW_MATRIX)*n;
#endif
}
void fragment(){
#ifdef GLOW
  float r=length(vQ), k=exp(-r*r*90.)*1.5+.13*pow(max(0.,1.-r),2.2); ALBEDO=vec3(0.); EMISSION=mix(vec3(.62,.86,.26),vec3(1.,1.,.72),exp(-r*r*160.))*k*vC.x; ALPHA=1.; FOG=vec4(0.);
#else
  vec3 c=vC, n=normalize(vWN); if(!FRONT_FACING) n=-n;
  weatherOn(c,vW,n,.15,0.); NORMAL=normalize((VIEW_MATRIX*vec4(n,0.)).xyz); ALBEDO=c; ROUGHNESS=INK; EMISSION=roofed(skyLight(c,n),roomAt(vW,n).x); FOG=fogAt(vW,CAMERA_POSITION_WORLD);
#endif
}
void light(){
#ifndef GLOW
  if(!LIGHT_IS_DIRECTIONAL){ DIFFUSE_LIGHT+=lampAt(LIGHT_COLOR,ATTENUATION,dot(NORMAL,LIGHT),SPECULAR_AMOUNT,vW,(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz); } else {
  vec3 so, s=sunIn(vW,ATTENUATION,so)/PI; DIFFUSE_LIGHT+=s*toon(dot(NORMAL,LIGHT))+so/PI; }
#endif
}
