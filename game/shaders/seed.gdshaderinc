/* four numbers of its own for each blade, stone and flower, out of its number in the row */
vec4 seedOf(int id,uint k){ uint h=uint(id)*747796405u+k*2891336453u+1u; vec4 r; for(int i=0;i<4;i++){ h=h*747796405u+2891336453u; uint w=((h>>((h>>28u)+4u))^h)*277803737u; w=(w>>22u)^w; r[i]=float(w>>8u)/16777216.; } return r; }
/* what lies behind the eye or beside the view is not worked out at all */
bool inView(vec2 p,float h,mat4 v,mat4 pr){ vec4 c=pr*(v*vec4(p.x,h+.25,p.y,1.)); return c.w>-1.&&abs(c.x)<max(c.w,0.)+2.5&&abs(c.y)<max(c.w,0.)+2.5; }
