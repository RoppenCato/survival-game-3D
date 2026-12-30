/* The black water at the bottom of the abyss: white where the fall strikes it, a patch of day where the sun reaches it (in the north), a gleam that lies towards the shore, the torch in it when he swims. After src/cave.js */
shader_type spatial;
render_mode unshaded, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
uniform vec2 at; uniform vec4 torch; uniform float open = 1.; uniform vec4 ashore;
varying vec3 vW;
void vertex(){ vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){ vec2 q=vW.xz-at; float T=uTime, d=length(q), n=texture(uN,vW.xz*.10+vec2(T*.02,-T*.03)).b, r=texture(uN,vec2(d*.16-T*.16,atan(q.y,q.x)*.3)).g, f=smoothstep(.50,.66,n*.5+r*.5+.32*exp(-d*.30));
  vec3 from, V=normalize(CAMERA_POSITION_WORLD-vW); float day=dayUnder(vW+vec3(0.,.5,0.),vec3(0.,1.,0.),from), rip=texture(uN,vW.xz*vec2(.55,.9)+vec2(T*.05,T*.04)).r*.55+texture(uN,vW.zx*1.4-vec2(T*.06,T*.03)).b*.45, fr=pow(1.-max(V.y,0.),3.);
  vec3 c=mix(vec3(.0012,.0030,.0044),vec3(.34,.46,.50)*(.10+.6*uCvK.x*open),f*exp(-d*.26)); c+=vec3(.10,.20,.23)*(day*.55+sunUnder(vW)*.60)*uCvK.x*(.25+.9*smoothstep(.50,.62,rip)); c+=vec3(.16,.25,.30)*fr*(.01+day*.5)*uCvK.x;
  if(ashore.w>0.){ vec2 sd=(vW.xz-ashore.xz)*vec2(1.,.62); float fine=texture(uN,vW.xz*vec2(.9,1.9)+vec2(T*.07,-T*.05)).b*.6+rip*.4; c+=vec3(.10,.15,.17)*exp(-dot(sd,sd)/(ashore.w*ashore.w))*(.03+.24*smoothstep(.50,.76,fine)); /* and along the shore, where it laps, a thin pale line */ }
  { float e=distance(vW,torch.xyz); c+=vec3(1.,.62,.32)*torch.w*smoothstep(.52,.64,rip)*.30/(1.+e*e*.16); } ALBEDO=c*uCvK.y; ROUGHNESS=0.; FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
