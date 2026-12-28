shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
/* the people: lifted in the shade and edged with the sky's light from the upper left, so that they never sink into the woods behind them */
#include "res://shaders/common.gdshaderinc"
instance uniform vec3 tint : source_color = vec3(1.); instance uniform float flash = 0.; instance uniform float fur = 0.; varying vec3 vW; varying vec3 vC;
void vertex(){ vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; vC=lin(CUSTOM0.rgb)*tint; }
void fragment(){ vec3 n=normalize(NORMAL), c=mix(vC,vec3(1.,.93,.84),flash), wn=normalize((INV_VIEW_MATRIX*vec4(n,0.)).xyz); float fr=1.-clamp(dot(VIEW,n),0.,1.), ul=clamp(dot(n,normalize(vec3(-.62,.70,.25)))*1.3,0.,1.), dk=mix(.5,1.,smoothstep(.06,.18,dot(c,vec3(.3,.6,.1)))); vec3 e=skyAt(c,vW,wn)*1.32; e+=mix(uHemG,uHemS,wn.y*.5+.5)*(c*vec3(.50,.56,.62)+vec3(.006,.008,.010))*smoothstep(.66,.84,fr)*ul*dk;
  /* fur: by night a beast near him takes the moon along its back, or a wolf could not be told from the grass before it bites; its markings stay. The amber eyes give a little of it back when they look this way. Never a light of its own: only more of the sky's */
  if(fur*uNight>.02&&uCvK.x<=0.){ float nr=fur*uNight*(1.-.85*uWx.y)*(1.-smoothstep(12.,18.,distance(vW,uHero))); /* on snow he stands out dark */ e+=uHemS*(c*(.35+1.75*smoothstep(-.1,.9,wn.y))+vec3(.070,.082,.098)*smoothstep(.50,.86,fr)*smoothstep(-.15,.55,wn.y))*nr;
    float ey=step(.20,c.r)*step(c.b,c.r*.05)*step(c.r*.30,c.g)*step(c.g,c.r*.68); e+=vec3(.62,.52,.24)*ey*nr*smoothstep(.10,.60,dot(VIEW,n))*.6; }
 ALBEDO=c; EMISSION=e; ROUGHNESS=1.; FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
/* a torch in his own hand is so near that it would burn him white, and leave half his face black: the light has a soft ceiling and goes further round a body than round a wall */
void light(){ if(!LIGHT_IS_DIRECTIONAL){ float m=max(LIGHT_COLOR.r,max(LIGHT_COLOR.g,LIGHT_COLOR.b))*ATTENUATION/PI*.28; DIFFUSE_LIGHT+=lampAt(LIGHT_COLOR,ATTENUATION/(1.+m*sqrt(m)),dot(NORMAL,LIGHT)*.80+.18,SPECULAR_AMOUNT,vW,(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz); } else { vec3 s=sunOn(vW)*ATTENUATION/PI; DIFFUSE_LIGHT+=s*toon(dot(NORMAL,LIGHT)); float bk=max(dot(-VIEW,LIGHT),0.), rf=1.-clamp(dot(VIEW,NORMAL),0.,1.); SPECULAR_LIGHT+=s*(ALBEDO*.95+.018)*smoothstep(.62,.84,rf)*smoothstep(.10,.8,bk)*1.1*mix(.5,1.,smoothstep(.06,.18,dot(ALBEDO,vec3(.3,.6,.1)))); }}
