/* Lightning (src/bolt.gd): bands that turn their flat side to the eye. Painted, not blurred: a core laid down white-hot in one uneven stroke, a violet edge round it as flat as a wash, and a faint light in the air further out.
   NORMAL: which way the band runs. CUSTOM0: which side of it, half its width, how far on it lies (the leader comes to it then), and what it is: +1 the light in the air, +2 for each fork it is out from the main way */
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
global uniform sampler2D uN : repeat_enable, filter_linear_mipmap_anisotropic;
global uniform float uTime;
instance uniform vec4 st = vec4(0.);   /* how far the leader has come; how bright the stroke is; which stroke it is; how far it has cooled */
varying vec3 v; varying flat float halo; varying flat float deep; varying float seen;
void vertex(){
  vec4 a=CUSTOM0; deep=floor(a.w*.5); halo=step(1.,a.w-deep*2.); /* (a half is added to it: two over two is not always one on a card) */
  vec3 p=VERTEX; float u=a.z;
  /* each stroke finds a way a little beside the last one's: more in the middle of its length than at its ends */
  vec2 q=vec2(u*7.3+deep*.37,st.z*.31+deep*.17); vec3 n=textureLod(uN,q,0.).rgb-.5, n2=textureLod(uN,q*4.1,0.).rgb-.5;
  p+=(n*vec3(5.,0.,5.)+n2*vec3(1.6,0.,1.6))*step(1.5,st.z)*sin(clamp(u,0.,1.)*3.14159)*clamp(length(VERTEX)*.02,0.,1.);
  vec3 c=(MODELVIEW_MATRIX*vec4(p,1.)).xyz; vec3 d=normalize(mat3(MODELVIEW_MATRIX)*NORMAL); vec3 s=cross(d,normalize(c)); float sl=length(s); s=sl>.001?s/sl:vec3(1.,0.,0.);
  float px=max(.0,-c.z)*2./(VIEWPORT_SIZE.y*PROJECTION_MATRIX[1][1]);  /* one point of the picture, there */
  float w=a.y; seen=1.;
  if(halo<.5){ float least=px*mix(2.6,1.7,min(1.,deep)); seen=clamp(w/least,0.,1.); seen=mix(1.,seen,min(1.,deep)); w*=.55+1.1*textureLod(uN,vec2(u*31.+deep*.37,.41+deep*.13),0.).g; w=max(min(w,px*VIEWPORT_SIZE.y*(.009+.014*textureLod(uN,vec2(u*47.+deep*.61,.77),0.).r)) /* right before the eye it is a stroke of the brush, not a plank */,least); w*=mix(1.,.55,step(st.y,.02))*mix(1.,.55,st.w); }
  v=vec3(a.x,u,w/px);
  if(halo>.5){ w=min(w,px*VIEWPORT_SIZE.y*.11); seen=smoothstep(.30,.95,sl)*mix(1.,smoothstep(18.,70.,-c.z),step(.5,deep)); }   /* seen end on, or a fork right by the eye, it would be facets */
  VERTEX=c+s*a.x*w; NORMAL=vec3(0.,0.,1.);
}
void fragment(){
  float s=abs(v.x), lead=step(st.y,.02)*(1.-step(.0001,st.w)), run=st.x;
  if(v.y>run+.0005) discard;
  float n=texture(uN,vec2(v.y*9.+deep*.31,v.x*.08+st.z*.37)).r, n2=texture(uN,vec2(v.y*41.,deep*.13+st.z*.21)).g;
  float forks=deep<.5?1.:mix(1.,.16,step(1.5,st.z))*mix(.95,.62,step(1.5,deep));   /* the forks burn with the first stroke; after that only the way that found the ground */
  vec3 c=vec3(0.);
  if(halo>.5){
    float g=max(0.,1.-s); g=g*g*g; c=vec3(.30,.36,.95)*g*seen*.34*(st.y*forks)*(1.-lead)*smoothstep(0.,.05,v.y);
  }else{
    float thin=1.-smoothstep(2.5,8.,v.z), edge=mix(.54,.74,thin)+.20*(n-.5)*(1.-thin), core=1.-smoothstep(edge-.10,edge,s), rim=1.-smoothstep(.74+.3*(n2-.5)*(1.-thin),.98,s);
    vec3 hot=vec3(1.30,1.34,1.42), violet=vec3(.42,.40,1.05);
    vec3 lit=mix(violet*.62*rim,hot,core)*(.35+.65*st.y)*step(.02,st.y);
    vec3 led=mix(vec3(.20,.18,.50)*rim,vec3(.62,.62,1.),core)*(.30+.9*exp(-(run-v.y)*16.));
    /* cooling: it falls apart into beads, and they go from violet to a dull red */
    float bead=smoothstep(.40+.34*st.w,.52+.34*st.w,n*.55+n2*.45); vec3 cold=mix(vec3(.62,.56,1.10),vec3(.72,.16,.07),smoothstep(.10,.60,st.w))*bead*(core*.9+rim*.18)*pow(1.-st.w,1.6)*step(.0001,st.w);
    c=(lit*(1.-step(.0001,st.w))+led*lead)*forks+max(cold,lit*step(.0001,st.w))*mix(1.,.25*(1.-smoothstep(.04,.22,st.w)),step(.5,deep)); c*=seen*seen*smoothstep(0.,.10,v.y);  /* it comes out of the cloud */
  }
  if(max(c.r,max(c.g,c.b))<.003) discard;
  ALBEDO=c; ALPHA=1.;
}
