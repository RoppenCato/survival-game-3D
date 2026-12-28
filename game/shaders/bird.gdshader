shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
/* the birds: one shape for all, a body, a tail and two wings of two parts, drawn as long and as broad as the kind is. The twelve numbers of a bird's transform carry its place and size, its way and bank, its flap, neck, breadth of wing and kind.
   UV.x: 0 the body, 1 a wing, 2 the head */
#include "res://shaders/common.gdshaderinc"
uniform vec3 uBody[6]; uniform vec3 uTip[6]; varying flat vec3 vK; varying vec3 vC; varying vec3 vW;
void vertex(){ mat4 m=transpose(MODEL_MATRIX); vec4 bp=m[0], bd=m[1], bs=m[2]; int k=int(bs.w+.5); vec3 p=VERTEX; float x=abs(p.x), part=UV.x; if(part>1.5) p.z+=bs.y;
  if(part>.5&&part<1.5){ p.z=p.z*bs.z-x*.05; float f=bs.x; p.y+=f*x+(x>.4?-(x-.4)*f*.55*sign(f):0.)+.05*x; p.x*=1.-.10*abs(f); } vC=mix(uBody[k],uTip[k],part>.5&&part<1.5?smoothstep(UV.y,1.,x):0.);
  p*=bp.w; float r=bd.w; p=vec3(p.x*cos(r)-p.y*sin(r),p.x*sin(r)+p.y*cos(r),p.z); vec3 f=normalize(bd.xyz), s=normalize(cross(vec3(0.,1.,0.),f)), u=cross(f,s); vec3 q=bp.xyz+s*p.x+u*p.y+f*p.z; /* paler from above, in its own shade from beneath */ vC*=.72+.38*step(0.,VERTEX.y-.015); /* a swallow: white below, a red throat */ if(k==4&&part!=1.&&VERTEX.y<.005) vC=mix(vec3(.62,.57,.48),vec3(.36,.10,.05),smoothstep(.16,.24,VERTEX.z)); vW=q; vK=vec3(0.); POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(q,1.)); }
void fragment(){ vec3 l=(uSunI*.30+uHemS*.42)*(FRONT_FACING?1.:1.); vec3 c=vC*l; vec4 g=fogAt(vW,CAMERA_POSITION_WORLD); float d=length(vW-CAMERA_POSITION_WORLD); ALBEDO=mix(c,g.rgb,clamp(g.a+d*.0004,0.,.8)); }
