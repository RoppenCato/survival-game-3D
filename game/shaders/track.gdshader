/* a foot's mark in the snow, and where nobody has gone the furrow his shins draw between one step and the next (src/rime.gd). It only makes the snow under it darker and bluer, and its rim a little lighter, so that it is right in
   every light. Of an instance: MODEL_MATRIX[1] = the hour it was made, how much of a furrow it is, a chance */
shader_type spatial;
render_mode unshaded, blend_mul, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "res://shaders/common.gdshaderinc"
uniform float uNow=0.; uniform float uStay=260.;
varying vec2 vQ; varying float vK; varying flat vec2 vF; varying float vFar;
void vertex(){ float age=(uNow-MODEL_MATRIX[1].x)/uStay; vQ=VERTEX.xz; vF=MODEL_MATRIX[1].yz; vec3 w=MODEL_MATRIX[3].xyz+MODEL_MATRIX[0].xyz*VERTEX.x+MODEL_MATRIX[2].xyz*VERTEX.z; float far=length(w-uEye);
  vK=(age<0.||age>1.)?0.:1.-smoothstep(.45,1.,age); vK*=1.-smoothstep(38.,60.,far/max(1.,length(MODEL_MATRIX[2].xyz)*2.)); VERTEX=(VIEW_MATRIX*vec4(w,1.)).xyz; POSITION=PROJECTION_MATRIX*vec4(VERTEX,1.); POSITION.z+=POSITION.w*.0004; if(vK<=0.) POSITION=vec4(0.,0.,-9.,1.); }
void fragment(){ vec2 q=vQ; float n=texture(uN,q*.21+vF.y).r-.5, n2=texture(uN,q*.55+vF.y*3.).g-.5; q+=vec2(n,n2)*.22;
  float h=length((q-vec2(0.,-.42))*vec2(1.75,2.25)), f=length((q-vec2(0.,.24))*vec2(1.45,1.62)); float foot=min(h,f), fur=length(q*vec2(1.22,1.04)); float d=mix(foot,fur,smoothstep(.25,.8,vF.x));
  float a=1.-smoothstep(.62,1.,d), rim=smoothstep(.80,1.,d)*(1.-smoothstep(1.,1.22,d))*smoothstep(1.,.86,max(abs(vQ.x),abs(vQ.y)));
  /* the light comes from one side: the wall towards it is in shade, the one across from it takes it */ float lean=clamp(q.x*.55-q.y*.25,-.5,.5);
  vec3 m=mix(vec3(1.),vec3(.64,.73,.88)*(1.+lean*.30),a); m*=1.+rim*.09; ALBEDO=mix(vec3(1.),m,vK); }
