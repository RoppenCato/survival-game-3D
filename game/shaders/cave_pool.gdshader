/* The still pool under the ground: the hall stands on its head in it (src/cave_life.gd takes that picture), a ring goes out from every drop. After src/cave.js */
shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
uniform sampler2D mirror : source_color, filter_linear, repeat_disable; uniform vec4 rings[6]; uniform float open = 1.;
varying vec3 vW;
void vertex(){ vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){ vec2 n=(vec2(texture(uN,vW.xz*.11+uTime*.006).r,texture(uN,vW.zx*.12-uTime*.005).r)-.5)*.010; float rim=0.;
  for(int i=0;i<6;i++){ float a=uTime-rings[i].z; if(a<0.||a>3.2) continue; vec2 d=vW.xz-rings[i].xy; float l=length(d), f=l-a*.95, s=exp(-f*f*26.)*exp(-a*1.2)*rings[i].w; n+=d/max(l,.05)*sin(f*17.)*s*.05; rim+=max(0.,sin(f*17.))*s; }
  vec3 r=texture(mirror,vec2(1.-SCREEN_UV.x,SCREEN_UV.y)+n).rgb, V=normalize(CAMERA_POSITION_WORLD-vW); float c=length(UV*2.-1.), fr=.30+.70*pow(1.-max(V.y,0.),2.2), sh=smoothstep(1.02,.62,c); vec3 deep=mix(vec3(.010,.022,.022),vec3(.002,.007,.010),sh)*(.35+.9*uCvK.x*open);
  ALBEDO=deep*uCvK.y+r*fr*vec3(.88,.97,1.)+vec3(.30,.38,.40)*rim*.20*(.3+uCvK.x*open)*uCvK.y; ALPHA=mix(.45,mix(.97,.52,smoothstep(.42,.68,c)),smoothstep(1.10,.80,c))*smoothstep(1.,.985,c); ROUGHNESS=0.; FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
