/* What the trolls' skin, hair and eyes share (tools/sculpt/trolls, docs/state/trolls.md). They stand in the same light as the other figures (figure.gdshader); of their own they have the hide: cracks, pores and
   warts finer than the net can hold, laid on by where each point lay as the troll was made (UV, UV2.x), so it moves with the skin; and the turning to stone. */
#include "res://shaders/common.gdshaderinc"
instance uniform float flash = 0.; instance uniform float melt = 0.;
instance uniform float stone = 0.;      /* how far the day has turned him, 0 to 1: it begins on the side the sun is on */
instance uniform vec3 lag = vec3(0.);   /* how far the ends of what hangs stay behind, in the world */
instance uniform float rime = 0.;       /* snow and ice lying on him */
varying vec3 vW; varying vec3 vC; varying vec3 vR; varying float vK;
const vec3 ROCK=vec3(.155,.158,.150);
/* 0 flesh, 1 stone: the front goes over him from the light's side, ragged */
float stoneAt(vec3 wn,vec3 rest,float nz){ if(stone<=0.) return 0.; float k=dot(wn,uSunD)*.5+.5; return smoothstep(-.10,.10,stone*1.75-(1.-k)*1.15-nz*.40+.02); }
float edgeAt(vec3 wn,float nz){ if(stone<=0.||stone>=1.) return 0.; float k=dot(wn,uSunD)*.5+.5, x=stone*1.75-(1.-k)*1.15-nz*.40+.02; return smoothstep(-.10,0.,x)*(1.-smoothstep(0.,.16,x)); }
/* the same edge of the sky, the same feet in the grass as every figure */
vec3 rimOf(vec3 c,vec3 n,vec3 wn,vec3 view){ float fr=1.-clamp(dot(view,n),0.,1.), ul=clamp(dot(n,normalize(vec3(-.62,.70,.25)))*1.3,0.,1.); return mix(uHemG,uHemS,wn.y*.5+.5)*(c*vec3(.50,.56,.62)+vec3(.006,.008,.010))*smoothstep(.66,.84,fr)*ul*mix(1.,mix(.45,1.,uNight),step(uCvK.x,0.)); }
vec3 nightFur(vec3 c,vec3 n,vec3 wn,vec3 view,vec3 p){ if(uNight<.02||uCvK.x>0.) return vec3(0.); float nr=uNight*(1.-.7*uWx.y)*(1.-smoothstep(16.,34.,distance(p,uHero))), fr=1.-clamp(dot(view,n),0.,1.); return uHemS*(c*(.30+1.3*smoothstep(-.1,.9,wn.y))+vec3(.050,.060,.074)*smoothstep(.50,.86,fr)*smoothstep(-.15,.55,wn.y))*nr; }
/* near the eye it melts away, and so does what of him would stand between the eye and the hero */
uniform float veil=.80;                 /* how wide a way is kept open to him, in metres: the hand of the very old one is five across */
bool melted(vec2 px,vec3 p,vec3 eye){ float mk=max(melt,1.-clamp((length(p-eye)-.35)/.45,0.,1.)); vec3 ch=uHero+vec3(0.,1.1,0.)-eye; float cl=length(ch), al=dot(p-eye,ch)/max(cl,.01); if(cl<16.&&al>0.&&al<cl-.7) mk=max(mk,.93*(1.-clamp((length(p-eye-ch*(al/cl))-veil)/(veil*.7),0.,1.))); return mk>.004&&fract(52.9829189*fract(dot(px,vec2(.06711056,.00583715))))<mk; }
