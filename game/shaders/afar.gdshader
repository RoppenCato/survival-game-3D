shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
/* lamps and windows seen from far off (src/cold.gd, src/sights.gd): only the nearest few of them are real lights, and a town of lanterns would be a town of small dark squares. Each has a soft round of warm air about it, and a pool of its light on the
   snow under it, which give way to the real ones as he comes near. INSTANCE_CUSTOM: x 0 the air, 1 the pool; y how large; z how strong */
#include "res://shaders/common.gdshaderinc"
uniform float uOn; uniform vec2 uFrom=vec2(15.,38.); /* so far off they come in: a lamp's own light is let go of nearer than a great fire's */ varying float vK; varying vec3 vW; varying float vP;
void vertex(){ vec3 o=MODEL_MATRIX[3].xyz; float s=INSTANCE_CUSTOM.y; vP=INSTANCE_CUSTOM.x; vec3 e=uEye-o; float d=length(e);
  if(vP<.5){ vec3 f=e/max(d,.01), r=normalize(cross(vec3(0.,1.,0.),f)), u=cross(f,r); float q=s*(1.+d*.0016); vW=o+(r*VERTEX.x+u*VERTEX.y)*q+f*.35; } else vW=o+vec3(VERTEX.x,0.,VERTEX.y)*s;
  vK=INSTANCE_CUSTOM.z*uOn*smoothstep(uFrom.x,uFrom.y,d); if(vK<.004) vW=o; VERTEX=(inverse(MODEL_MATRIX)*vec4(vW,1.)).xyz; }
void fragment(){ vec2 q=UV*2.-1.; float r=dot(q,q), a=max(0.,1.-r); a=vP<.5?a*a*(.20+.80*exp(-r*9.)):a*a; vec4 g=fogAt(vW,uEye); ALBEDO=vec3(1.,.50,.165)*a*vK*(1.-g.a); }
