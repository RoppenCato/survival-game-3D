/* Still water a hand deep on the floor of the cave: dark, the day standing in it upside down, the torch a small light in it, rings where he treads or a drop falls. CUSTOM0.r: how deep. */
shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
uniform vec4 torch; uniform vec4 rings[6];
varying vec3 vW; varying float vD;
void vertex(){ vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; vD=CUSTOM0.r; }
void fragment(){ vec2 g=(vec2(texture(uN,vW.xz*.17+uTime*.006).r,texture(uN,vW.zx*.19-uTime*.005).r)-.5)*.045; float rim=0.;
  for(int i=0;i<6;i++){ float a=uTime-rings[i].z; if(a<0.||a>2.6) continue; vec2 d=vW.xz-rings[i].xy; float l=length(d), f=l-a*.75, s=exp(-f*f*40.)*exp(-a*1.5)*rings[i].w; g+=d/max(l,.05)*sin(f*24.)*s*.35; rim+=max(0.,sin(f*24.))*s; }
  vec3 n=normalize(vec3(g.x,1.,g.y)), V=normalize(CAMERA_POSITION_WORLD-vW), r=reflect(-V,n), from; float fr=.16+.84*pow(1.-max(dot(n,V),0.),1.9);
  /* what the water gives back: the light that is in the air some metres along the way it is thrown */ float d1=dayUnder(vW+r*1.6,r,from), d2=dayUnder(vW+r*5.,r,from), day=max(d1,d2*1.2)*mix(.30,1.15,smoothstep(.36,.62,texture(uN,(vW+r*4.).xz*.11).r*.6+texture(uN,(vW+r*4.).zx*.37).b*.4)); vec3 back=mix(vec3(.60,.86,1.26),vec3(1.05,1.02,.90),smoothstep(.03,.30,day))*pow(day,.8)*2.4*uCvK.x;
  /* the rock over it, as his torch lights it: where the look thrown back meets a roof some way up */ vec3 q=vW+r*min(3.2/max(r.y,.12),9.), L=torch.xyz-q; float lit=torch.w/(1.+dot(L,L)*.10), grain=texture(uN,q.xz*.13).r*.6+texture(uN,q.zx*.47+q.y*.2).b*.4; back+=vec3(.62,.40,.22)*lit*mix(.18,1.7,smoothstep(.36,.64,grain));
  L=torch.xyz-vW; float dt=length(L), sp=max(dot(r,L/dt),0.); vec3 fire=vec3(1.,.60,.26)*torch.w*(pow(sp,420.)*9.+pow(sp,30.)*.60);
  float deep=smoothstep(.0,.55,vD); vec3 bed=vec3(.020,.015,.010)*(uCvK.x*day*1.5+torch.w/(1.+dt*dt*.10)*1.4);
  ALBEDO=(bed+(back+fire)*fr+vec3(.42,.36,.28)*(rim*.16+/* where it draws up on the shore a thin line of light stands */ smoothstep(.02,.07,vD)*smoothstep(.17,.09,vD)*.50)*(torch.w/(1.+dt*dt*.12)+uCvK.x*day))*uCvK.y; ALPHA=smoothstep(.0,.10,vD)*mix(.42,.94,max(deep,fr)); ROUGHNESS=0.; FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
