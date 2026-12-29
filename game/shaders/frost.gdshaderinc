/* winter's ice, what the sea and the ice both ask (src/ice.gd): how much of the season there is, how far the nearest land is (metres) */
global uniform float uIce; global uniform sampler2D uIceD : filter_linear, repeat_disable; global uniform vec4 uIceA;
/* where the sea never freezes only the lakes have ice */
#define seaIce (uIceA.z>0.?uIce:0.)
float offAt(vec2 p){ vec2 u=(p-uIceA.xy)/uIceA.zw+.5/vec2(textureSize(uIceD,0)); return u.x<=0.||u.y<=0.||u.x>=1.||u.y>=1.?1e4:textureLod(uIceD,u,0.).r; }
/* the water lies still where there is ice about */
float calmAt(vec2 p){ return uIce<=0.?0.:uIce*.94*(1.-smoothstep(150.,185.,offAt(p))); }
