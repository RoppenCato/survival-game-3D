shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
/* the clouds with a shape: painted cards set out over the sky. The twelve numbers of a card's transform carry its place, its size and its haze. Three tones with a soft border: what the light strikes, the body, the underside */
#include "res://shaders/common.gdshaderinc"
uniform sampler2D uAt : filter_linear_mipmap_anisotropic, repeat_disable; uniform vec3 uLs; uniform vec3 uBs; uniform vec3 uUs; uniform vec3 uLf; uniform vec3 uBf; uniform vec3 uUf; uniform vec3 uSd; uniform vec4 uCell[12];
varying vec2 vU; varying vec2 vP; varying vec3 vV; varying vec3 vL; varying flat vec4 vC; varying flat float vG; varying float vH;
void vertex(){ mat4 m=transpose(MODEL_MATRIX); vec4 iA=m[0], iB=m[1], iC=m[2]; vec3 c=iA.xyz, f=normalize(c), r=normalize(cross(f,vec3(0.,1.,0.))), u=cross(r,f); vec4 q=uCell[int(iB.z+.5)]; vec2 p=VERTEX.xy; vec3 cr=INV_VIEW_MATRIX[0].xyz, cu=INV_VIEW_MATRIX[1].xyz, cb=INV_VIEW_MATRIX[2].xyz; float ct=sqrt(max(.25,-dot(f,cb))); vec3 w=c+(cr*p.x*iB.x+cu*p.y*iB.y)*ct; float x=(p.x*iB.w)*.5+.5; vP=vec2(x*q.z,p.y*q.w); vU=(q.xy+vP)/vec2(2048.,1024.); vH=p.y; vV=w; vG=iA.w; vC=iC; vL=vec3(dot(uSd,r)*iB.w,dot(uSd,u),-dot(uSd,f));
  POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w+uEye,1.)); POSITION.z=POSITION.w*.000056; }
void fragment(){ vec4 t=texture(uAt,vU); float pw=length(vec2(dFdx(vP.x),dFdy(vP.x)))+.0001, sd=(t.r-.5)*24., dp=t.a*80.; vec2 np=vP/512.; float b1=texture(uN,np*1.9+vC.w).r-.5, b2=texture(uN,vec2(np.x*3.1+np.y,np.y*5.6)+vC.w).r-.5; sd+=b1*3.2+b2*1.4; if(vG<.995) sd=min(sd,dp-(1.-vG)*26.+b1*18.*(1.-vG));
  float soft=max(pw*.8,1.1+2.6*(1.-smoothstep(.03,.16,vH))), k=smoothstep(-soft,soft,sd); if(k<.004) discard;
  vec3 v=normalize(vV), n=vec3(t.g*2.-1.,t.b*2.-1.,0.); n.z=sqrt(max(0.,1.-dot(n.xy,n.xy))); float back=smoothstep(.15,-.85,vL.z); vec3 L=normalize(vec3(vL.x*1.15,max(vL.y,-.05)*.9+.30+.16*smoothstep(.3,.9,vL.z),min(max(vL.z,-.15)*.7+.30,.62))); float l=dot(n,L)+b2*.13+b1*.13;
  float a=clamp(dot(normalize(v.xz+vec2(.00001)),normalize(uSd.xz+vec2(.00001)))*.5+.5,0.,1.), as=smoothstep(.30,.95,a); vec3 lt=mix(uLf,uLs,as), bd=mix(uBf,uBs,as), un=mix(uUf,uUs,as);
  float kl=smoothstep(.46+.16*back,.64+.16*back,l), ku=1.-smoothstep(.0,.30,l+vH*.55-.04-.10*back); vec3 c=mix(bd,lt,kl); c=mix(c,un,ku); float ps=max(dot(v,uSd),0.); c+=lt*(1.-smoothstep(1.5,9.,sd))*smoothstep(-.1,.45,dot(n.xy,normalize(vL.xy+vec2(0.,.001))))*smoothstep(.02,.16,vH)*pow(ps,10.)*.55*(1.-uNight*.6);
  float ln=smoothstep(.2,1.6,sd)*(1.-smoothstep(2.6,4.6,sd))*(1.-smoothstep(.05,.42,vH+l*.25))*smoothstep(-.06,.10,b1); c=mix(c,un*vec3(.74,.80,.90),ln*.55*(1.-uNight));
  float h=max(v.y,0.); c=mix(c,airCol(v,uHor),clamp(vC.y+.38*exp(-h*6.),0.,.9)); k*=smoothstep(.02,.75,vG); float fz=1.-smoothstep(-.005,.075,v.y); c=mix(c,airCol(v,uFogC),fz*.62); k*=1.-fz*.35; k*=mix(.985,.90,uNight); ALBEDO=c; ALPHA=k; }
