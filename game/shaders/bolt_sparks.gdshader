/* What flies out where lightning strikes (src/bolt.gd): streaks that arc and fall, bounce once, and lie glowing. VERTEX: which way and how fast; CUSTOM0: which side of the streak, its head or its tail, its luck, how thick */
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
instance uniform float t = 0.; instance uniform float low = 0.; instance uniform float big = 1.;      /* seconds since; how far below the ground is; how strong the stroke was */
varying vec3 v;
vec3 at(vec3 way,float a,float luck){
  a=max(a,0.); float k=1.1; vec3 p=way*(1.-exp(-k*a))/k; p.y-=4.9*a*a;
  if(p.y<low){ /* down: one low hop, and then it lies */ float down=(way.y+sqrt(max(0.,way.y*way.y-19.6*low)))/9.8, b=max(0.,a-down), h=.22+.2*luck; p.y=low+max(0.,(1.6+luck*1.2)*b-4.9*b*b); p.xz=way.xz*(1.-exp(-k*(down+min(b,h)*.45)))/k; }
  return p; }
void vertex(){
  vec4 a=CUSTOM0; vec3 way=VERTEX*mix(.7,1.,big); float life=.55+1.15*a.z*a.z+.25*a.z, u=t/life;
  vec3 h=at(way,t,a.z), q=at(way,t-.030,a.z); vec3 A=(MODELVIEW_MATRIX*vec4(h,1.)).xyz, B=(MODELVIEW_MATRIX*vec4(q,1.)).xyz;
  vec3 d=A-B; float l=length(d); d=l>.0005?d/l:vec3(1.,0.,0.); vec3 c=mix(A,B,a.y), s=normalize(cross(d,normalize(c))); float px=-c.z*2./(VIEWPORT_SIZE.y*abs(PROJECTION_MATRIX[1][1]));
  float w=max(.011*a.w*(1.-.6*u),px*.9); c+=s*a.x*w+d*(a.y<.5?1.:-1.)*w; if(u>1.) c=vec3(0.,0.,10.);
  v=vec3(a.x,a.y,u); VERTEX=c; NORMAL=vec3(0.,0.,1.);
}
void fragment(){
  vec3 c=mix(vec3(1.5,1.35,1.10),vec3(1.35,.72,.22),smoothstep(.05,.40,v.z)); c=mix(c,vec3(.75,.16,.04),smoothstep(.45,.95,v.z));
  c*=(1.-smoothstep(.45,1.,abs(v.x)))*mix(1.,.15,v.y)*(1.-smoothstep(.80,1.,v.z)); if(max(c.r,c.g)<.004) discard; ALBEDO=c; ALPHA=1.;
}
