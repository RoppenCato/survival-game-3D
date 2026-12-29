/* a breath in the cold: a small pale cloud out of a mouth, which goes the way it was blown, widens, rises a little and is gone in a second and a half (src/rime.gd).
   Of an instance: MODEL_MATRIX[0] = which way and how fast, [1] = when, how great, a chance */
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "res://shaders/common.gdshaderinc"
varying vec2 v; varying float k; varying float q; varying vec3 vW;
void vertex(){ vec3 way=MODEL_MATRIX[0].xyz, b=MODEL_MATRIX[1].xyz; float big=max(b.y,.01), life=1.25+.35*sqrt(big), t=(uTime-b.x)/life; k=t; q=b.z; v=VERTEX.xy; float s=t*life;
  vec3 p=MODEL_MATRIX[3].xyz+way*(1.-exp(-s*2.6))/2.6+vec3(uWind.x,0.,uWind.y)*s*s*.12+vec3(0.,.05*s+.05*s*s,0.)*sqrt(big); vW=p; float r=(.035+.165*sqrt(clamp(t,0.,1.)))*big, a=q*6.28+t*.7;
  vec4 c=VIEW_MATRIX*vec4(p,1.); VERTEX=c.xyz+vec3(mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*VERTEX.xy*r,0.); POSITION=PROJECTION_MATRIX*vec4(VERTEX,1.); if(t<0.||t>1.) POSITION=vec4(0.,0.,-9.,1.); }
void fragment(){ float n=texture(uN,v*.15+q+k*.05).r, n2=texture(uN,v*.36+q*3.).g, r=length(v)+(n-.5)*.60+(n2-.5)*.35; if(r>.94) discard; vec3 c=vec3(.90,.94,1.);
  ALBEDO=skyAt(c,vW,vec3(0.,1.,0.))*1.25+c*sunOn(vW)*.35; ALPHA=smoothstep(0.,.10,k)*(1.-smoothstep(.20,1.,k))*.55*(1.-smoothstep(.10,.94,r)); }
