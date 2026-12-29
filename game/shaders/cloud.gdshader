shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
/* The clouds with a shape: bodies of mist hung out over the sky as cards. The twelve numbers of a card's transform carry its place, its size and its haze. How the light falls into each from six sides is worked out beforehand (tools/sky/clouds.py);
   here it is weighed by where the sun stands, so that one picture is right before him, behind the cloud and down at the sea. The hour gives three colours: what the light strikes, the body, the hollows. */
#include "res://shaders/common.gdshaderinc"
uniform sampler2D uAa : filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D uAb : filter_linear_mipmap_anisotropic, repeat_disable; uniform vec3 uLs; uniform vec3 uBs; uniform vec3 uUs; uniform vec3 uLf; uniform vec3 uBf; uniform vec3 uUf; uniform vec3 uSd; uniform vec3 uCa; uniform vec3 uCb; uniform vec4 uCell[16]; uniform vec2 uGo;
varying vec2 vU; varying vec2 vP; varying vec3 vV; varying vec3 vL; varying flat vec4 vC; varying flat vec4 vQ; varying flat float vG;
void vertex(){ mat4 m=transpose(MODEL_MATRIX); vec4 iA=m[0], iB=m[1], iC=m[2]; vec3 c=iA.xyz; c.xz+=uGo*(iC.x<.1?step(iC.y,.01):iC.x>1.7?1.15:iC.x>1.2?1.9:0.); vec3 f=normalize(c), r=normalize(cross(f,vec3(0.,1.,0.))), u=cross(r,f); vQ=uCell[int(iB.z+.5)]; vec2 p=VERTEX.xy; vec3 cr=INV_VIEW_MATRIX[0].xyz, cu=INV_VIEW_MATRIX[1].xyz, cb=INV_VIEW_MATRIX[2].xyz; float ct=sqrt(max(.25,-dot(f,cb)));
  vec3 w=c+(cr*p.x*iB.x+cu*p.y*iB.y)*ct; vU=vec2(p.x*iB.w*.5+.5,1.-p.y); vP=vec2(p.x*iB.x,p.y*iB.y)/600.; vV=w; vG=iA.w; vC=iC; vL=vec3(dot(uSd,r)*iB.w,dot(uSd,u),-dot(uSd,f));
  POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w+uEye,1.)); POSITION.z=POSITION.w*.000056; }
void fragment(){
  /* it is never quite still: its heads roll over slowly, the foot less */
  float n1=texture(uN,vP*1.5+vec2(vC.w,vC.w*3.1-uTime*.0021)).r-.5, n2=texture(uN,vP*1.3+vec2(vC.w*2.3+uTime*.0017,vC.w+.4)).r-.5, up=1.-vU.y; vec2 q=vU+vec2(n1,n2)*vec2(.026,.034)*(.35+.65*smoothstep(0.,.4,up))*smoothstep(0.,.08,vU.x)*smoothstep(1.,.92,vU.x);
  vec2 at=vQ.xy+clamp(q,vec2(.001),vec2(.999))*vQ.zw; vec4 a=texture(uAa,at), b=texture(uAb,at); float n3=texture(uN,vP*7.+vec2(vC.w*5.1,vC.w)).r-.5; float off=(1.-vG)*1.60; float k=a.a*smoothstep(off-.30,off+.02,b.a+(n1+n2)*.55*step(vG,.999)); k*=smoothstep(-.06,.34,b.a+.17+n3*.62); if(k<.004) discard;
  vec3 v=normalize(vV); float rag2=step(1.2,vC.x); vec3 L=vec3(vL.x,max(vL.y,-.10)*.95+.20,vL.z); L/=length(L); vec3 L2=L*L; float s=(L.x>0.?a.r:a.g)*L2.x+(L.y>0.?a.b:b.r)*L2.y+(L.z>0.?b.b:b.g)*L2.z, am=a.b*.62+b.b*.38;
  float e=clamp(dot(normalize(v.xz+vec2(.00001)),normalize(uSd.xz+vec2(.00001)))*.5+.5,0.,1.), as=smoothstep(.30,.95,e); vec3 lt=mix(uLf,uLs,as), bd=mix(uBf,uBs,as), un=mix(uUf,uUs,as);
  /* under a coming storm he sees its dark side; a rag under the cover has no light on it; a roll of the closed cover: its back light, its belly dark */ float dk=min(vC.x,1.), rag=rag2*step(vC.x,1.7), rol=step(1.7,vC.x); lt=mix(lt,mix(uCb*1.12,lt,.35*(1.-vC.z)),dk); bd=mix(bd,mix(uCa,uCb,.55),dk); un=mix(un,uCa*.86,dk); lt=mix(lt,mix(uCa,uCb,.30),rag); bd=mix(bd,mix(uCa,uCb,.12),rag); un=mix(un,uCa*.92,rag); lt=mix(lt,uCb*1.06,rol); bd=mix(bd,mix(uCa,uCb,.52),rol); un=mix(un,uCa,rol);
  float back=smoothstep(.25,-.75,vL.z), kl=smoothstep(.20,.84,s)*(1.-.35*back), ku=smoothstep(.06,.80,am+up*.12)*(1.-.52*back); kl*=1.-.80*smoothstep(.15,.55,L.y)*(1.-smoothstep(.03,.24,up)); ku*=1.-.45*smoothstep(.15,.55,L.y)*(1.-smoothstep(.02,.20,up)); vec3 c=mix(un,bd,ku); c=mix(c,lt,kl);
  /* the sun behind it shines through where it is thin */
  float ps=max(dot(v,uSd),0.), thin=1.-b.a; c+=lt*thin*smoothstep(-.02,.22,up)*(pow(ps,8.)*.20+pow(ps,60.)*.60)*(1.-dk*.8)*(1.-uNight*.55);
  float h=max(v.y,0.); c=mix(c,airCol(v,uHor),clamp(vC.y+.26*exp(-h*6.),0.,.9)); if(uFlash.z>.01) c+=vec3(.62,.70,.86)*uFlash.z*(.10+.8*pow(max(dot(normalize(v.xz),uFlash.xy),0.),6.)*exp(-h*2.))*(.5+.7*am);
  float fz=1.-smoothstep(-.005,.075,v.y); vec3 ac=airCol(v,uFogC); c=mix(c,ac,fz*.62); k*=1.-fz*.35; k*=mix(1.,smoothstep(0.,.20,vU.x)*smoothstep(1.,.80,vU.x),rol); c=mix(c,ac*1.05+.015,uMist.x*(1.-smoothstep(0.,.16,v.y))*.9); k*=mix(1.,.965,uNight)*(1.-uMist.x*.55)*mix(1.,.90,rol); ALBEDO=c; ALPHA=k; }
