shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_back;
#include "res://shaders/troll.gdshaderinc"
/* an eye: wet, and with a mirror at its back, as a wolf's: it gives a torch back to whoever holds it. Never a light of its own: no torch, no gleam. shine: how much of the torch comes to it (src/troll.gd);
   gleam: its colour */
instance uniform float shine = 0.; uniform vec3 gleam : source_color = vec3(.86,.80,.52);
uniform vec3 iris : source_color = vec3(.66,.44,.14); uniform float wide = .62; uniform float pupil = .26; uniform float slit = 1.; uniform float rays = .9;      /* the iris and the pupil, as parts of the ball; rays: how streaked it is (0 a blind man's milk); slit: how much narrower than high the pupil is */
varying vec2 vU;
void vertex(){ vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; vC=lin(CUSTOM0.rgb); vK=UV2.x; vU=UV; }
void fragment(){ if(!IN_SHADOW_PASS&&melted(FRAGCOORD.xy,vW,uEye)) discard; vec3 n=normalize(NORMAL), wn=normalize((INV_VIEW_MATRIX*vec4(n,0.)).xyz), c=vC; float d=length(vU), an=atan(vU.y,vU.x), fw=fwidth(d)+.01, dp=length(vU*vec2(slit,1.)), io=1.-smoothstep(wide-fw,wide+fw,d); vec3 ic=lin(iris)*(1.-rays*.5+rays*fract(sin(floor(an*9.)*12.9+vK*40.)*43758.5))*(1.35-.95*smoothstep(wide*.45,wide,d)); c=mix(c,ic,io); c=mix(c,vec3(.004),1.-smoothstep(pupil-fw,pupil+fw,dp)); float st=smoothstep(.3,.6,stone); c=mix(c,ROCK*.8,st); c=mix(c,vec3(1.,.93,.84),flash);
  float ir=io*(1.-st), look=smoothstep(.45,.95,dot(VIEW,n)); vec3 r=reflect(-VIEW,n), wr=normalize((INV_VIEW_MATRIX*vec4(r,0.)).xyz); vec3 e=skyAt(c,vW,wn)*1.2+skyAt(vec3(.55),vW,wr)*smoothstep(.55,.8,wr.y)*.35*(1.-st)+(skyAt(vec3(1.),vW,vec3(0.,1.,0.))*.8+vec3(.01))*smoothstep(.975,.988,dot(n,normalize(vec3(-.28,.26,.92))))*(1.-st);      /* a glint of the sky, wherever it is seen from */
  e+=gleam*ir*look*shine*(.55+.45*smoothstep(.6,1.,dot(VIEW,n))); ALBEDO=c; EMISSION=onBoard(e,c,n,CAMERA_VISIBLE_LAYERS); ROUGHNESS=.05; FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
void light(){ float gl=smoothstep(.985,.995,dot(NORMAL,normalize(LIGHT+VIEW))); if(!LIGHT_IS_DIRECTIONAL){ DIFFUSE_LIGHT+=lampAt(LIGHT_COLOR,ATTENUATION,dot(NORMAL,LIGHT)*.7+.3,SPECULAR_AMOUNT,vW,(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz); SPECULAR_LIGHT+=LIGHT_COLOR*ATTENUATION/PI*gl*.5*(1.-stone); }
  else { vec3 so, s=sunIn(vW,ATTENUATION,so)/PI; DIFFUSE_LIGHT+=s*toon(dot(NORMAL,LIGHT))+so/PI; SPECULAR_LIGHT+=s*gl*1.2*(1.-stone); }}
