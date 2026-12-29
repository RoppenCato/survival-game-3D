shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
/* A sod of turf torn up (src/rite.gd): under it earth and roots, on it the ground's own colour where it lay (alpha 1 in its paint) */
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/land.gdshaderinc"
instance uniform vec3 lay = vec3(0.); /* where it lay, and 1 for sand or bare earth: no grass on it */
varying vec3 vW; varying vec3 vC; varying vec3 vWN;
void vertex(){ vec3 c=lin(CUSTOM0.rgb); vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; vWN=normalize(MODEL_NORMAL_MATRIX*NORMAL); if(CUSTOM0.a>.5){ Ground g; vec2 p=lay.xy+VERTEX.xz; vec2 h=hAt(p); vec3 q=groundCol(p,h.r,h.g,1.,g); float tip=smoothstep(0.,.16,VERTEX.y); c=mix(mix(q,g.C,.6)*.80,g.C*1.30+vec3(.03,.04,.004),tip); if(VERTEX.y>.005&&g.grass<.3){ VERTEX.y*=.1; } vWN=normalize(mix(vWN,normalize(MODEL_NORMAL_MATRIX*vec3(0.,1.,0.)),tip)); c=mix(c,vec3(.82,.85,.88),uWx.y*(.3+.5*tip)); } vC=c; }
void fragment(){ vec3 c=vC, wn=normalize(vWN); if(!FRONT_FACING) wn=-wn; c*=1.+(texture(uN,vW.xz*.9+vW.y).r-.5)*.5; weatherOn(c,vW,wn,.30,.4); NORMAL=normalize((VIEW_MATRIX*vec4(wn,0.)).xyz); ALBEDO=c; ROUGHNESS=.3; EMISSION=skyAt(c,vW,wn); FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
void light(){ if(!LIGHT_IS_DIRECTIONAL){ DIFFUSE_LIGHT+=lampAt(LIGHT_COLOR,ATTENUATION,dot(NORMAL,LIGHT),SPECULAR_AMOUNT,vW,(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz); } else { vec3 so, s=sunIn(vW,ATTENUATION,so); DIFFUSE_LIGHT+=s*toon(dot(NORMAL,LIGHT))/PI+so/PI; } }
