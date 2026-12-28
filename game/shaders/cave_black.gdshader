/* The black water at the bottom of the abyss: white where the fall strikes it, a patch of day where the sun reaches it through the roof, the torch in it when he swims. After src/cave.js */
shader_type spatial;
render_mode unshaded, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
uniform vec2 at; uniform vec4 torch;
varying vec3 vW;
void vertex(){ vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){ vec2 q=vW.xz-at; float T=uTime, d=length(q), n=texture(uN,vW.xz*.10+vec2(T*.02,-T*.03)).b, r=texture(uN,vec2(d*.16-T*.16,atan(q.y,q.x)*.3)).g, f=smoothstep(.50,.66,n*.5+r*.5+.32*exp(-d*.30));
  vec3 from, V=normalize(CAMERA_POSITION_WORLD-vW); float day=dayUnder(vW+vec3(0.,.5,0.),vec3(0.,1.,0.),from), rip=texture(uN,vW.xz*vec2(.55,.9)+vec2(T*.05,T*.04)).r*.55+texture(uN,vW.zx*1.4-vec2(T*.06,T*.03)).b*.45, fr=pow(1.-max(V.y,0.),3.);
  vec3 c=mix(vec3(.0012,.0030,.0044),vec3(.34,.46,.50)*(.10+.6*uCvK.x),f*exp(-d*.26)); c+=vec3(.10,.20,.23)*(day*.55+sunUnder(vW)*.60)*uCvK.x*(.25+.9*smoothstep(.50,.62,rip)); c+=vec3(.16,.25,.30)*fr*(.01+day*.5)*uCvK.x;
  { float e=distance(vW,torch.xyz); c+=vec3(1.,.62,.32)*torch.w*smoothstep(.52,.64,rip)*.30/(1.+e*e*.16); } ALBEDO=c*uCvK.y; ROUGHNESS=0.; FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
