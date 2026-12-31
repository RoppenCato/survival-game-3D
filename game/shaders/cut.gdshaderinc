/* A piece of building cut to fit (src/fit.gd): only what lies between cutBox.x and .y aside and .z and .w along is there, and under the two slopes y = x + y*x and z + w*x of cutTop.
   For the strip of a roof past its gable that comes down on a lower roof (cutTop.w under -500) it is what lies under that roof that is not there: under y = x + y*x + z*z, between two places along its slope that w holds both of (Eaves._along).
   reach: how far down each of the four posts of a floor on posts goes, 0: none there, -1: as they are made. */
instance uniform vec4 cutBox = vec4(-99.,99.,-99.,99.);
instance uniform vec4 cutTop = vec4(99.,0.,99.,0.);
/* and a line on either side that need not go along it (src/askew.gd): kept where z + w*z <= x <= x + y*z */
instance uniform vec4 cutSide = vec4(99.,0.,-99.,0.);
instance uniform vec4 reach = vec4(-1.);
/* where a roof ends (src/eaves.gd). x: its foot's line, from where its eaves bend out (0: they do not), y how steep it is (10 more: a short piece, whose foot lies at .5), z how much higher its tip at the gable is at the top, w what this is: 1 and -1 the strip past the gable, toward which side;
   2 the wind-board there, 3 the thatch over the top, 4 an outer corner, 5 an inner one, 6 what stands on the peak. z below nought: another roof lies over its top, and what that covers goes down under it (Eaves.LAID): so many centimetres * 10000, whole as far down from its top as * 100, none left at, in steps of two; its underside stays */
instance uniform vec4 lean = vec4(0.);
varying vec3 vO;
float leanTo(float u){ float t=clamp((u-.72)/.61,0.,1.); return t*t*(2.-t); }
vec3 leanOut(vec3 v){ float m=abs(lean.w); if(lean.x<=0.&&lean.z==0.) return v; float sh=step(5.,lean.y), pt=lean.y-10.*sh, ft=1.-.5*sh, dn=0.;
  if(lean.z<0.){ int c=int(.5-lean.z); float a=float(c/100%100)*.02, b=float(c%100)*.02, u=m>3.5&&m<4.5?max(v.x,v.z):m>4.5&&m<5.5?min(v.x,v.z):v.z; dn=float(c/10000)*.01*(1.-smoothstep(a,b,u+ft))*clamp((v.y-(ft-u)*pt)/.25,0.,1.); }
  if(lean.z>0.&&m>.5){ float t=m>1.5&&m<2.5?clamp(1.+v.x*sign(lean.w)/.5,0.,1.):m>5.5?1.:clamp((v.x*sign(lean.w)-.5)/.5,0.,1.), k=m>5.5?1.:m>2.5?1.-.5*abs(v.z):clamp((ft-v.z)*.5/ft,0.,1.); v.y+=lean.z*t*t*k; }
  if(lean.x>0.){ float o=lean.x-1., u=m>4.5&&m<5.5?min(v.x,v.z):m>3.5&&m<4.5?max(v.x,v.z):v.z, s=leanTo(u-o), h=v.y-(lean.x-u)*pt;
    v.y+=s*(clamp(h,0.,.35)*.20-.36*.12*pt); if(m>3.5&&m<4.5){ v.x+=.36*leanTo(v.x); v.z+=.36*leanTo(v.z); } else if(m>4.5&&m<5.5){ if(v.x>v.z) v.z+=.36*s; else v.x+=.36*s; } else v.z+=.36*s; }
  v.y-=dn; return v; }
vec3 cutPost(vec3 v,float post){
  if(post>.5&&reach.x>-.5){ float d=v.z<0.?(v.x<0.?reach.x:reach.y):(v.x<0.?reach.w:reach.z);
    if(d<=0.) v=vec3(0.,-.1,0.); else if(d<1.2){ if(v.y<-.14) v.y=-.14+(v.y+.14)*max(d-.14,.0)/1.06; } else v.y=max(v.y,-.90)+min(v.y+.90,0.)*(d-.90)/.30; }
  return v; }
bool cutOff(){ if(cutSide.x<98.||cutSide.z>-98.){ float z=vO.z; if(lean.x>0.) z+=.36*leanTo(z-lean.x+1.); if(vO.x>cutSide.x+cutSide.y*z||vO.x<cutSide.z+cutSide.w*z) return true; }
  if(vO.x<cutBox.x||vO.x>cutBox.y||vO.z<cutBox.z||vO.z>cutBox.w) return true;
  if(cutTop.w<-500.){ vec3 v=leanOut(vO); float t=cutTop.w+4096., i=floor(t/8.+.5); return vO.z>t-8.*i&&vO.z<i/8.-4.&&v.y<cutTop.x+cutTop.y*v.x+cutTop.z*v.z; }
  return vO.y>cutTop.x+cutTop.y*vO.x||vO.y>cutTop.z+cutTop.w*vO.x; }
