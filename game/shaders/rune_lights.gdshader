shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
/* the northern lights that come down to the cairn on Vardey (src/rune_cairn.gd): a thin band, and from each of its edges the rays that stand up, as they do in the sky: the lower edge is bright and sharp, and they
   thin out into violet above it. UV.x: which point along it, the front first; UV.y: 0 the tops of the left rays, 1 and 2 the band's edges, 3 the tops of the right ones. pts: where it goes, w how far along;
   sides: which way is across, z how many times as wide. Painted, not shining: one sees the land through it, and at night it is no brighter than by day */
uniform vec4 pts[64]; uniform vec4 sides[64]; uniform float k=1.; uniform float clk=0.; uniform float wide=.80; uniform float ends=1.; uniform float night=0.; /* 0: its front is as broad as the rest */
varying float along; varying float row; varying float far; varying float big;
float h1(float i){ return fract(sin(i*91.7+3.1)*437.5); }
float n1(float x){ float i=floor(x), f=fract(x); f=f*f*(3.-2.*f); return mix(h1(i),h1(i+1.),f); }
void vertex(){
	int i=int(UV.x+.5); row=UV.y; far=UV.x/63.; along=pts[i].w; big=sides[i].z;
	float lat=UV.y<1.5?-1.:1.; bool top=UV.y<.5||UV.y>2.5;
	float w=wide*mix(1.,mix(.35,1.,smoothstep(0.,.13,far))*mix(1.,.55,smoothstep(.45,1.,far)),ends)*(1.+.16*sin(along*.62/big+lat*1.3-clk*.7));
	vec3 s=vec3(sides[i].x,0.,sides[i].y), p=pts[i].xyz+s*lat*w;
	p.y+=.05*big*sin(along*1.3/big+clk*1.9+lat)*smoothstep(.05,.2,far);
	if(top){ float g=mix(1.,smoothstep(.02,.24,far),ends); p.y+=(1.05+.50*sin(along*.43/big+clk*.6+lat*1.7)+.25*sin(along*1.1/big-clk*.9))*g*big; p+=s*lat*(.30+.22*sin(along*.7/big-clk*1.1+lat))*g; }
	VERTEX=p; }
void fragment(){
	float a; vec3 c; vec3 green=vec3(.115,.620,.265), pale=vec3(.60,.95,.66), rose=vec3(.36,.17,.52); float l=along/big;
	if(row>1.&&row<2.){ float x=(row-1.5)*2., bend=n1(l*.75-clk*.40)*2.6+n1(l*.21+clk*.15)*3., b=n1(x*3.1+bend+7.), t=n1(x*9.+bend*2.2+n1(l*.8)*.9), gap=n1(l*.95+x*1.1-clk*.25);
		float edge=smoothstep(.70,.93,abs(x))*(1.-smoothstep(.975,1.,abs(x)));
		c=mix(green,pale,clamp(smoothstep(.55,.9,t)*.55+edge*.75,0.,1.)); a=(.07+.30*smoothstep(.35,.80,b)+.26*smoothstep(.58,.86,t))*mix(.22,1.,smoothstep(.25,.7,gap))+.50*edge*mix(.55,1.,gap); }
	else { float d=row<1.?1.-row:row-2., side=row<1.?0.:37., r=n1(l*2.6+n1(l*.31-clk*.35+side)*3.8+side), f=n1(l*8.5+clk*.25+side), g=n1(l*.42+clk*.18+side);
		float up=mix(.30,1.,r*.6+g*.4);                                              /* how far up this ray stands */
		c=mix(mix(pale,green,smoothstep(0.,.16,d)),rose,smoothstep(.25,.80,d/up)); a=(1.-smoothstep(up*.25,up,d))*(.10+.55*smoothstep(.30,.75,r)*(.55+.45*f)); a+=.30*(1.-smoothstep(0.,.07,d))*mix(.5,1.,g); }
	a*=mix(1.,smoothstep(0.,.06,far),ends)*(1.-smoothstep(.50,1.,far))*k;
	ALBEDO=c*mix(1.,.62,night); ALPHA=clamp(a*mix(1.,.58,night),0.,.85); }
