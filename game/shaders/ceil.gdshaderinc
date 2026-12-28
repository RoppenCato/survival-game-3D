/* The closed cover of cloud, seen from below: how much of it there is in a direction (src/clouds.gd, closed_at). uFr: its two edges along the wind, how far to the sides, whether there is any. uCk: how sharp its rolls are, how low, the rain under it, the red slit at the sun's side. */
const vec2 uWd=vec2(.9162,.4008); uniform vec4 uFr=vec4(-9.,-9.,99.,0.); uniform vec4 uCk; uniform float uDr;
float nl(vec2 p){ return textureLod(uN,p,0.).r; }
vec2 onDeck(vec3 v){ vec2 q=v.xz/(max(v.y,0.)+.16); return vec2(dot(q,uWd),dot(q,vec2(-uWd.y,uWd.x))); }
float ceilK(vec3 v){ if(uFr.w<=.003) return 0.; vec2 q=onDeck(v); float j=(nl(vec2(q.x-uFr.x,q.y)*.085+.21)-.5)*3.0+(nl(vec2(q.x-uFr.x,q.y)*.31)-.5)*.9; return smoothstep(-.22,.22,uFr.x-q.x+j)*smoothstep(-.22,.22,q.x-uFr.y+j)*(1.-smoothstep(uFr.z-.3,uFr.z+.3,abs(q.y)+j))*uFr.w; }
