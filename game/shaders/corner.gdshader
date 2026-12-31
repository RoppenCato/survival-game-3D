shader_type canvas_item;
render_mode unshaded;
/* The corner he holds a piece by (src/ui/points.gd): the edges that meet there as if a lamp lay in it, each thick at the corner and drawn out to a fine point, with a line of ink about it that holds it off bright wood
   and off snow, and a glow round it. All of them are asked at once how near they are, so that nothing is drawn twice where they meet. In points of the glass. */
uniform vec4 seg[20]; uniform vec2 wide[20]; uniform int many = 0;      /* from, to; half as thick as it is there and there */
uniform vec3 tone : source_color = vec3(1.,.72,.26); uniform vec3 heart : source_color = vec3(1.,.95,.74); uniform vec3 air : source_color = vec3(1.,.7,.26);
uniform float halo = 24.; uniform float soft = .5; uniform float much = 1.; uniform vec2 lamp = vec2(0.); uniform float rim = 1.1; uniform float ink_a = .55;
varying vec2 p;
void vertex(){ p=VERTEX; }
void fragment(){
  float core=0., mid=0., ink=0., glow=1.2*exp(-dot(p-lamp,p-lamp)/(halo*halo*2.4));
  for(int i=0;i<many;i++){
    vec2 a=seg[i].xy, d=seg[i].zw-a; float t=clamp(dot(p-a,d)/max(dot(d,d),.01),0.,1.), r=distance(p,a+d*t), w=mix(wide[i].x,wide[i].y,t);
    float s=step(wide[i].y,wide[i].x*.5), f=1.-smoothstep(.80,1.,t)*s;      /* s: it runs out to a point; else it is one of a ring */
    core=max(core,f*smoothstep(w+.7,w-.7,r)); mid=max(mid,(1.-.75*t*s)*smoothstep(w*.85,0.,r)); ink=max(ink,f*smoothstep(w+rim+.8,w+rim-.8,r));
    glow=max(glow,(1.-.6*t*s)*exp(-r*r/(halo*halo))); }
  float g=clamp(glow*soft,0.,1.), k=ink*ink_a;
  vec3 c=air*g*(1.-k)+vec3(.035,.015,.006)*k; float a=g*(1.-k)+k;
  c=mix(c,mix(tone,heart,mid),core); a=mix(a,1.,core);
  COLOR=vec4(c/max(a,.001),a*much); }
