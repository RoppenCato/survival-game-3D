shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
/* the pale sweep a blade leaves: VERTEX.x along the way it has gone, VERTEX.y from the hand to the point */
uniform vec4 uA[40]; uniform vec4 uB[40]; uniform int uC=3; varying vec2 vQ;
vec4 at(int i,float e){ int j=clamp(i,0,uC-1); vec4 a=uA[j]; return vec4(mix(a.xyz,uB[j].xyz,e),a.w); }
void vertex(){ float f=VERTEX.x*float(uC-1), e=VERTEX.y; int j=min(uC-2,int(f)); float t=f-float(j); vec4 p=at(j-1,e), q=at(j,e), r=at(j+1,e), s=at(j+2,e); vec4 w=.5*(2.*q+(r-p)*t+(2.*p-5.*q+4.*r-s)*t*t+(3.*q-p-3.*r+s)*t*t*t); vQ=vec2(clamp(mix(q.w,r.w,t),0.,1.),e); POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w.xyz,1.)); }
void fragment(){ float a=vQ.x*vQ.x*smoothstep(0.,.75,vQ.y); a*=mix(.62,1.,smoothstep(.80,.93,vQ.y)); ALBEDO=vec3(1.,.896,.694); ALPHA=a*.78; }
