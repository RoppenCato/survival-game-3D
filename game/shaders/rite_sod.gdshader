shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
/* A sod of turf torn up (src/rite.gd): under it earth and roots, on it the ground's own colour where it lay (alpha 1 in its paint) */
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/land.gdshaderinc"
instance uniform vec3 lay = vec3(0.); /* where it lay, and 1 for sand or bare earth: no grass on it */
varying vec3 vW; varying vec3 vC; varying vec3 vWN; varying float vG; varying vec3 vO;
void vertex(){ vec3 c=lin(CUSTOM0.rgb); vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; vWN=normalize(MODEL_NORMAL_MATRIX*NORMAL); if(CUSTOM0.a>.5){ Ground g; vec2 p=lay.xy+VERTEX.xz; vec2 h=hAt(p); vec3 q=groundCol(p,h.r,h.g,1.,g); float tip=smoothstep(0.,.16,VERTEX.y); c=mix(mix(q,g.C,.6)*.80,g.C*1.30+vec3(.03,.04,.004),tip); if(VERTEX.y>.005&&g.grass<.3){ VERTEX.y*=.1; } vWN=normalize(mix(vWN,normalize(MODEL_NORMAL_MATRIX*vec3(0.,1.,0.)),tip)); c=mix(c,vec3(.82,.85,.88),uWx.y*(.3+.5*tip)); } vC=c; vG=CUSTOM0.a; vO=VERTEX; }
void fragment(){ vec3 c=vC, wn=normalize(vWN); if(!FRONT_FACING) wn=-wn; vec4 n1=texture(uN,vO.xz*1.7+vO.y*.6+lay.xy), n2=texture(uN,vec2(vO.x*7.+vO.z*3.,vO.z*7.-vO.y*9.)*.9); if(vG>.5) c*=.72+.62*smoothstep(.30,.70,n1.r*.4+n2.g*.6); else c*=.62+.85*smoothstep(.25,.75,n1.g*.5+n2.r*.5); weatherOn(c,vW,wn,.30,.4); NORMAL=normalize((VIEW_MATRIX*vec4(wn,0.)).xyz); ALBEDO=c; ROUGHNESS=.3; EMISSION=skyAt(c,vW,wn); FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
void light(){ if(!LIGHT_IS_DIRECTIONAL){ DIFFUSE_LIGHT+=lampAt(LIGHT_COLOR,ATTENUATION,dot(NORMAL,LIGHT),SPECULAR_AMOUNT,vW,(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz); } else { vec3 so, s=sunIn(vW,ATTENUATION,so); DIFFUSE_LIGHT+=s*toon(dot(NORMAL,LIGHT))/PI+so/PI; } }
