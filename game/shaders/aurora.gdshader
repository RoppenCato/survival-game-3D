shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
/* the northern lights (src/aurora.gd): a curtain hanging far up in the north, seen from under it. It is looked for along the sight in thin layers one over the other: each layer has the same folds, a little weaker, so that they hang down as rays.
   Green below, a breath of violet at the top. Soft: it moves as slowly as smoke, and the stars are seen through it */
#include "res://shaders/common.gdshaderinc"
uniform float uOn; varying vec3 d;
float n1(vec2 p){ return textureLod(uN,p,0.).r; }
void vertex(){ d=VERTEX; POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(VERTEX+uEye,1.)); POSITION.z=POSITION.w*.00005; }      /* behind all that stands on the earth, the clouds before it (cloud.gdshader) */
/* the folds as seen from above: a long line that wanders, and another behind it */
float folds(vec2 p,float t){ float w=(n1(p*.021+vec2(t*.0011,.0))-.5)*9.+(n1(p*.060+vec2(.3,t*.0024))-.5)*3.1; float y=p.y+w; float a=exp(-pow(abs(y-5.2)/.42,2.)), b=exp(-pow(abs(y-8.6)/.75,2.))*.6; float ray=.45+.75*smoothstep(.34,.68,n1(vec2(p.x*.118+w*.05,t*.0052)))*smoothstep(.30,.62,n1(vec2(p.x*.41+w*.11,.37+t*.0090))); return (a+b)*ray*smoothstep(.26,.66,n1(vec2(p.x*.013-t*.0008,.71))); }
void fragment(){ vec3 v=normalize(d); vec3 c=vec3(0.); if(v.y>.03&&uOn>.003){ float t=uTime, j=fract(sin(dot(FRAGCOORD.xy,vec2(12.9898,78.233)))*43758.5453); vec2 q=vec2(v.x,-v.z)/(v.y+.10);
    for(int i=0;i<18;i++){ float h=(float(i)+j)/18.; float f=folds(q*(3.1+h*1.5),t); c+=mix(vec3(.16,.86,.46),vec3(.42,.28,.74),smoothstep(.25,.95,h))*f*exp(-h*2.6)*(1.-exp(-h*26.)); }
    c*=smoothstep(.03,.20,v.y)*(1.-.55*smoothstep(.55,.95,v.y))/18.; }
  ALBEDO=c*uOn; }
