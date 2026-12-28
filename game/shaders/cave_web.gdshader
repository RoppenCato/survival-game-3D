/* A cobweb in the corner of wall and roof: spokes from a hub, rounds that hang a little between them, some of them torn; it stirs, and is only seen near by where light falls on it. UV: out from the wall, down from the roof. */
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
uniform vec4 torch;
varying vec3 vW; varying flat float vOwn; varying float vFar;
void vertex(){ vOwn=INSTANCE_CUSTOM.r; float k=UV.x*UV.y*4.; VERTEX.z+=(sin(uTime*.8+vOwn*30.)*.018+.05)*k; vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; vFar=distance(vW,uEye); }
float hash(float n){ return fract(sin(n*12.9898+vOwn*78.233)*43758.5453); }
void fragment(){ vec2 h=vec2(.30+.10*vOwn,.34), d=UV-h; float r=length(d), a=atan(d.y,d.x), px=length(fwidth(UV))*.75+.0002;
  /* how far it is that way to the wall, the roof, or the long thread that shuts it off */ vec2 u=d/max(r,.0001); float R=9.; if(u.x<0.) R=min(R,h.x/-u.x); if(u.y<0.) R=min(R,h.y/-u.y); float g=u.x+u.y; if(g>0.) R=min(R,(1.04-h.x-h.y)/g);
  float n=15., s=a/6.2832*n+.5*n, i=floor(s), f=s-i, bent=(hash(mod(i,n))-.5)*.35; float e=abs(fract(s+bent*.0)-.5); /* the middle between two spokes */ float spoke=(.5-e)*6.2832/n*r;
  float t=r/R, sag=r*(1.+.10*(1.-e*2.)), k=sag/R*13., ring=abs(fract(k)-.5)*R/13., torn=step(.16,hash(floor(k)*3.1+mod(i,n)*7.7));
  float edge=abs(t-.985)*R, w=.0011; float line=max(1.-smoothstep(w,w+px*1.6,spoke),max((1.-smoothstep(w*.7,w*.7+px*1.6,ring))*torn*step(1.4,k)*step(t,.90)*.75,(1.-smoothstep(w,w+px*1.6,edge))*step(0.,g))); line*=step(t,1.)*min(1.,w*2.6/px+.25);
  float dt=distance(vW,torch.xyz); vec3 from; float day=dayUnder(vW,vec3(0.,1.,0.),from); vec3 c=vec3(.62,.56,.48)*torch.w/(1.+dt*dt*.10)+vec3(.55,.62,.70)*day*2.6*uCvK.x; ALBEDO=c*uCvK.y; ALPHA=line*clamp(dot(c,vec3(.5)),0.,1.)*.62*(1.-smoothstep(4.5,8.5,vFar))*smoothstep(.35,.8,vFar); ROUGHNESS=0.; FOG=vec4(0.); }
