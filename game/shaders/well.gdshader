/* Down into a well: a disc across the ring of stones, above the grass and the ground, and in it a shaft that is only drawn: where the look would meet its wall or the
   water a metre down. src/village.gd (_down) */
shader_type spatial;
render_mode unshaded, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
const float R=.45, WATER=1.02;
varying vec3 vP; varying vec3 vW;
void vertex(){ vP=VERTEX; vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
/* the wall of field stones: cells of uneven size round the shaft, each a little lighter or darker, black between them; moss near the top */
vec2 rnd(vec2 i){ return fract(sin(vec2(dot(i,vec2(127.1,311.7)),dot(i,vec2(269.5,183.3))))*43758.5); }
vec3 wall(vec3 p){ float a=atan(p.z,p.x)/6.2832+.5; const float N=12.; vec2 q=vec2(a*N,-p.y/.165+3.), i=floor(q), f=q-i, me=vec2(0.); float m1=9., m2=9.;
  for(int y=-1;y<2;y++) for(int x=-1;x<2;x++){ vec2 g=vec2(float(x),float(y)), k=i+g; k.x=mod(k.x,N); vec2 r=g+.5+(rnd(k)-.5)*vec2(.62,.50)-f; float d=dot(r*r,r*r); d=sqrt(d); if(d<m1){ m2=m1; m1=d; me=k; } else if(d<m2) m2=d; }
  float gap=1.-smoothstep(.03,.20,sqrt(m2)-sqrt(m1)), h=rnd(me+7.).x; vec3 c=mix(vec3(.17,.155,.125),vec3(.36,.325,.265),h)*(1.10-.75*m1); c=mix(c,vec3(.15,.19,.06),smoothstep(.46,.62,texture(uN,vec2(a*3.,p.y*1.3)).r)*exp(p.y*3.)*.7); return mix(c,vec3(.022,.020,.018),gap*.9)*vec3(1.16,1.,.80); }
void fragment(){ vec3 o=vec3(vP.x,0.,vP.z), d=normalize((inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.)).xyz-vP); d=-d;
  if(d.y>-.001) discard;
  float A=dot(d.xz,d.xz), B=dot(o.xz,d.xz), C=dot(o.xz,o.xz)-R*R, t=C>=0.?0.:(-B+sqrt(max(B*B-A*C,0.)))/max(A,1e-5), tw=WATER/-d.y; vec3 up=vec3(0.,1.,0.), c;
  if(t<tw){ vec3 p=o+d*t; c=skyLight(wall(p),up)*(.10+.95*exp(p.y*2.3)); }
  else { /* the water: dark, and the round of the sky on its head in it, with the ring's black edge */ vec3 p=o+d*tw; vec2 w=(vec2(texture(uN,vW.xz*.6+uTime*.013).r,texture(uN,vW.zx*.7-uTime*.011).r)-.5)*.10; vec2 q=p.xz+(d.xz/-d.y+w)*WATER; float sky=1.-smoothstep(R*.90,R*1.02,length(q)), fr=.10+.90*pow(1.-clamp(-d.y,0.,1.),2.6);
    c=skyLight(vec3(.030,.048,.046),up)*.45+mix(uTop,uHor,.35)*sky*fr*.75; c+=skyLight(wall(vec3(normalize(q+vec2(1e-4))*R,-.35).xzy),up)*(1.-sky)*fr*.35; }
  ALBEDO=c; ROUGHNESS=0.; FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
