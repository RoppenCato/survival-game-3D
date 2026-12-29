shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
/* a laid rope from a to b, hanging a little between them; always turned to the eye and never thinner than a point of the picture */
uniform vec3 a; uniform vec3 b; uniform float sag=0.; uniform float wide=.022; uniform float long=1.; uniform float air=0.; /* 1: no rope but the stroke a fast thing leaves in the air, thinning out behind it */ varying vec2 q; varying float thin;
vec3 on(float u){ vec3 p=mix(a,b,u); p.y-=sag*4.*u*(1.-u); return p; }
void vertex(){ q=vec2(UV.x,UV.y*2.-1.); vec3 p=(VIEW_MATRIX*vec4(on(UV.x),1.)).xyz, u=(VIEW_MATRIX*vec4(on(min(1.,UV.x+.02))-on(max(0.,UV.x-.02)),0.)).xyz; vec3 s=normalize(cross(u,p)+vec3(0.,1e-5,0.));
	float least=-p.z*1.5/(VIEWPORT_SIZE.y*abs(PROJECTION_MATRIX[1][1])); thin=wide/least; least*=1.+air*1.6*UV.x; POSITION=PROJECTION_MATRIX*vec4(p+s*max(wide,least)*q.y,1.); }
void fragment(){ float t=fract(q.x*long*9.+q.y*.5); float lay=smoothstep(0.,.25,t)*(1.-smoothstep(.75,1.,t)); vec3 c=mix(vec3(.36,.25,.15),vec3(.80,.68,.46),mix(.7,lay,clamp(thin-.6,0.,1.))); ALBEDO=mix(c,vec3(.14,.09,.06),smoothstep(.62,.95,abs(q.y))*clamp(thin,0.,1.)); if(air>.5){ if(fract(q.x*7.+q.y*.3)>q.x*1.3+.12) discard; ALBEDO=vec3(1.,.96,.86); } }
