shader_type canvas_item;
/* struck: the edge of the picture reddens an instant, most on the side the blow came from. Nothing shakes. */
uniform float k=0.; uniform vec2 from=vec2(0.,1.); uniform float all=.35; uniform float wide=2.4;
void fragment(){ vec2 q=UV*2.-1.; vec2 e=vec2(max(0.,abs(q.x)-1.+.62/wide*2.)*wide/1.24,max(0.,abs(q.y)-.38)/.62); float edge=max(e.x,e.y); edge=edge*edge; float side=smoothstep(-.1,1.,dot(normalize(q*vec2(1.,1.)+vec2(.0001)),from)); float a=edge*(all+(1.-all)*side*1.5); COLOR=vec4(.52,.05,.03,clamp(a*k,0.,.85)); }
