shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_add;
/* the great stars, in their figures: a painted point each, a firm middle and a breath of light round it. They turn about the north with the small ones (sky.gdshader). UV: which corner; UV2: how faint, and a number of its own */
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/ceil.gdshaderinc"
uniform float uStar; uniform vec3 uMoonP; uniform float uMoonF; varying vec4 vC; varying vec2 vQ; varying float vS;
void vertex(){ vec3 ax=vec3(0.,.8201,-.5721); float c=cos(-uStar), s=sin(-uStar); vec3 w=normalize(VERTEX), v=w*c+cross(ax,w)*s+ax*dot(ax,w)*(1.-c); float big=clamp((4.6-UV2.x)/4.6,0.,1.15), lit=smoothstep(.72-.34*big,.98-.20*big,uNight);
  lit*=smoothstep(.015,.16,v.y)*(1.-ceilK(v))*(1.-uMist.x*.9)*(1.-.45*(1.-big)*(.5+.5*cos(uMoonF))*smoothstep(0.,.3,uMoonP.y)); lit*=.82+.18*sin(uTime*(1.1+UV2.y*1.7)+UV2.y*90.)*(1.-.4*big); vC=vec4(COLOR.rgb,lit*(.45+.55*big)); vS=big; vQ=UV*2.-1.;
  vec4 q=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(v*2200.,0.)); q.xy+=vQ*(4.6+13.*big*big)*VIEWPORT_SIZE.y/1440./VIEWPORT_SIZE*q.w; q.z=q.w*.00005; POSITION=lit<.004||v.y<0.?vec4(2.,2.,2.,1.):q; }
void fragment(){ float r=length(vQ), k=smoothstep(.62,.30,r)+.16*vS*exp(-r*r*3.)*smoothstep(1.,.7,r); ALBEDO=vC.rgb*1.05; ALPHA=clamp(vC.a*k,0.,1.); }
