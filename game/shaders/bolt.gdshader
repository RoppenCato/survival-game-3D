/* Lightning (src/bolt.gd). The mesh is a drawing of one, a height of one from the ground to the cloud; it is hung up here between where it strikes and its place in the sky AS THEY STOOD TO THE EYE when it came: the angle between
   them is its height, so that it is seen as it was drawn from wherever he looks at it, and its thickness is kept in angles too. In the world it leans a little away from him.
   VERTEX: how far to the side, how high. CUSTOM0: which side of the line, how wide, what it is, how bright */
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
global uniform sampler2D uN : repeat_enable, filter_linear_mipmap_anisotropic;
instance uniform vec4 st = vec4(0.);   /* how far the leader has come; how bright the stroke is; which stroke it is; how far it has cooled */
instance uniform vec3 head = vec3(0.,100.,0.);   /* its place in the sky, and the eye, both from where it strikes */
instance uniform vec3 eye = vec3(0.,0.,10.);
instance uniform float wide = .1;      /* half its thickness at the ground, in metres */
varying vec4 v; varying flat float kind; varying flat float deep;
void vertex(){
  vec4 a=CUSTOM0; deep=floor(a.z/8.); kind=floor(a.z-deep*8.);
  float dA=length(eye), dB=length(head-eye); vec3 A=-eye/dA, B=(head-eye)/dB, R=normalize(cross(B,A)); float om=acos(clamp(dot(A,B),-1.,1.)), px=2./(VIEWPORT_SIZE.y*abs(PROJECTION_MATRIX[1][1]));
  float x=VERTEX.x, y=VERTEX.y, w=0., up=0., seen=1.;
  /* each stroke finds a way a hair beside the last one's */
  float mid=sin(clamp(y,0.,1.)*3.1416)*step(1.5,st.z); x+=((textureLod(uN,vec2(y*1.3,st.z*.31),0.).r-.5)*.014+(textureLod(uN,vec2(y*7.,st.z*.53),0.).g-.5)*.005)*mid;
  float body=wide/dA*mix(1.,.50,smoothstep(0.,.9,y));
  if(kind<.5){ w=a.y*body*(.72+.62*textureLod(uN,vec2(y*17.+deep*.37,.41+deep*.13),0.).g)*mix(1.,.42,step(st.y,.02))*mix(1.,.45,st.w); float least=px*mix(1.5,.85,min(1.,deep)); seen=clamp(w/least,0.,1.); w=max(w,least); }
  else if(kind<1.5) w=a.y*body*8.5+px*3.;
  else if(kind<2.5) w=max(min(4.2/dA,.40),body*22.);
  else if(kind<3.5){ w=.30*om; up=.13*om*a.y; }
  else { w=min(max(2.1/dA,px*22.),.40); up=w*a.y; }
  float al=y*om+up, out_=x*om+a.x*w, at=clamp(al,-.02,om), d=dA*dB*sin(om)/(dA*sin(at)+dB*sin(om-at));
  if(kind>3.5) d=dA-min(.9,dA*.12);      /* the light of the place it strikes lies before what stands there */
  vec3 dir=(A*sin(om-al)+B*sin(al))/sin(om); vec3 p=eye+(dir*cos(out_)+R*sin(out_))*d;
  v=vec4(a.x,y,kind>2.5?a.y:w/px,a.w*seen); VERTEX=(MODELVIEW_MATRIX*vec4(p,1.)).xyz; NORMAL=vec3(0.,0.,1.);
}
void fragment(){
  float s=abs(v.x), y=v.y, front=1.-st.x, live=step(.02,st.y), cold=step(.0001,st.w), lead=(1.-live)*(1.-cold), b=st.y;
  float forks=deep<.5?1.:mix(1.,.10,step(1.5,st.z));      /* the forks burn with the first stroke; after that only the way that found the ground */
  vec3 c=vec3(0.);
  if(kind<.5){
    if(y<front-.0005) discard;
    float thin=1.-smoothstep(2.,5.,v.z), core=1.-smoothstep(mix(.60,.10,thin),1.,s); core*=core*(3.-2.*core)*.35+.65;
    vec3 lit=mix(vec3(.62,.58,1.25),vec3(1.45,1.45,1.55),smoothstep(.15,.75,core))*core*(.30+.70*b)*live;
    vec3 led=vec3(.60,.58,1.05)*core*(.22+.9*exp(-(y-front)*22.));
    /* it goes out in lumps, long and short, each at its own pace: the hot ones last, and none has an edge */
    float e=y+(texture(uN,vec2(y*.9,.37)).r-.5)*.30, n=texture(uN,vec2(e*1.7,deep*.13+.11)).r*.62+texture(uN,vec2(e*5.3,deep*.21+.3)).g*.38;
    vec3 cools=mix(vec3(.66,.60,1.20),vec3(.80,.22,.10),smoothstep(.12,.70,st.w))*core*pow(1.-st.w,mix(9.,1.3,smoothstep(.36,.62,n)));
    c=(lit+led*lead)*forks+cools*cold*(1.-live)*(deep<.5?1.:.12); c*=v.w*smoothstep(1.,.93,y);
  }else if(kind<2.5){
    if(y<front-.0005||live<.5&&(cold<.5||kind>1.5||deep>.5)) discard;
    float g=max(0.,1.-s*s);
    if(live<.5) c=vec3(.44,.34,.95)*(g*g*g/(1.+9.*s*s))*.30*pow(1.-st.w,2.5)*(.35+1.1*texture(uN,vec2(y*7.,0.)).r)*smoothstep(1.,.90,y);
    else if(kind<1.5) c=vec3(.50,.45,1.15)*(g*g*g/(1.+9.*s*s))*(.15+.75*b)*forks*v.w*smoothstep(1.,.90,y);
    else c=vec3(.30,.29,.78)*(g*g*g/(1.+7.*s*s))*b*.46*smoothstep(1.02,.80,y)*smoothstep(-.01,.06,y);
  }else{
    if(live<.5) discard;
    float r=length(vec2(v.x,v.z)), g=max(0.,1.-r*r);
    if(kind<3.5){ float n=texture(uN,vec2(v.x*.13+.2,v.z*.09+st.x*.01)).r*.6+texture(uN,vec2(v.x*.41,v.z*.23+.5)).g*.4; c=mix(vec3(.26,.28,.62),vec3(.95,.97,1.15),smoothstep(.35,1.,g*g))*g*g*g*(.25+1.3*smoothstep(.25,.75,n))*b*.50; }
    else c=(vec3(.42,.40,.98)*g*g*g/(1.+10.*r*r)+vec3(1.2,1.2,1.3)*pow(max(0.,1.-r*4.2),2.))*(.10+.95*b);
  }
  c+=(texture(uN,FRAGCOORD.xy*.0137).r-.5)*.012*step(.004,max(c.r,c.b));      /* no steps in the soft light */
  if(max(c.r,max(c.g,c.b))<.003) discard;
  ALBEDO=max(c,vec3(0.)); ALPHA=1.;
}
