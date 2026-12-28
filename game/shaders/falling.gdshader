shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
/* a falling star: a thin line from A to B, brightest at its head */
uniform vec3 A=vec3(0.,1.,0.); uniform vec3 B=vec3(0.,1.,.1); uniform float uK; varying vec2 q;
void vertex(){ q=VERTEX.xy; vec3 p=normalize(mix(A,B,q.x)), s=normalize(cross(A,B)); POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4((p+s*q.y*.0016*(.25+.75*q.x))*2150.,0.)); POSITION.z=POSITION.w*.00006; }
void fragment(){ ALBEDO=vec3(.94,.97,1.); ALPHA=clamp((1.-q.y*q.y)*q.x*q.x*uK*.9,0.,1.); }
