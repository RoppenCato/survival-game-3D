/* What every shader shares: the light and the air of the hour (set each frame by src/sky.gd), and the land the hero walks on. Ported from the browser version's src/shade.js. */
global uniform float uTime; global uniform vec2 uWind; global uniform float uSea; global uniform vec3 uHero; global uniform vec3 uEye;
global uniform sampler2D uN : repeat_enable, filter_linear_mipmap_anisotropic;
global uniform vec3 uSunD; global uniform vec3 uSunI; global uniform vec3 uSunC; global uniform vec3 uHemS; global uniform vec3 uHemG; global uniform vec3 uBounce;
global uniform vec3 uSunP; global uniform vec3 uTop; global uniform vec3 uHor; global uniform vec3 uFogC; global uniform float uFogD; global uniform vec3 uGlow; global uniform vec3 uBelt; global uniform float uGk; global uniform float uNight;
global uniform vec2 uCs; global uniform float uShade;
float toon(float l){ return smoothstep(-.02,.1,l)*.62+smoothstep(.38,.54,l)*.38; }
vec3 lin(vec3 c){ return mix(pow((c+.055)/1.055,vec3(2.4)),c/12.92,step(c,vec3(.04045))); }
/* the air far off takes the sun's glow on his side of the sky and the blue across from it */
vec3 airCol(vec3 v,vec3 c){ float a=clamp(dot(normalize(v.xz+vec2(.00001)),normalize(uSunP.xz+vec2(.00001)))*.5+.5,0.,1.), l=1.-smoothstep(.05,.55,abs(v.y)); c=mix(c,uBelt,(1.-a)*(1.-a)*.55*uGk*l); return mix(c,uGlow,pow(a,5.)*.62*uGk*l); }
vec4 fogAt(vec3 p,vec3 eye){ vec3 rd=p-eye; float d=length(rd); return vec4(airCol(rd/d,uFogC),(1.-exp(-uFogD*uFogD*d*d))*.86+.14*(1.-exp(-d*.0009))); }
/* the shadows of the clouds, going over the land */
float cloudSh(vec2 p){ vec2 q=p+uCs; float a=textureLod(uN,q*.0037,0.).r*.68+textureLod(uN,q*.0113+.3,0.).r*.32; return smoothstep(.50,.60,a); }
vec3 sunAt(vec2 p){ return uSunI*(1.-uShade*cloudSh(p)); }
/* the light that is not the sun's: the sky over it, the ground under it, and the warmth the sunlit ground throws back up */
vec3 skyLight(vec3 a,vec3 n){ float up=n.y*.5+.5; return a*(mix(uHemG,uHemS,up)+uBounce*(1.-up))/PI; }
