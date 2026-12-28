/* A piece of building cut to fit (src/fit.gd): only what lies between cutBox.x and .y aside and .z and .w along is there, and under the two slopes y = x + y*x and z + w*x of cutTop.
   reach: how far down each of the four posts of a floor on posts goes, 0: none there, -1: as they are made. */
instance uniform vec4 cutBox = vec4(-99.,99.,-99.,99.);
instance uniform vec4 cutTop = vec4(99.,0.,99.,0.);
instance uniform vec4 reach = vec4(-1.);
varying vec3 vO;
vec3 cutPost(vec3 v,float post){
  if(post>.5&&reach.x>-.5){ float d=v.z<0.?(v.x<0.?reach.x:reach.y):(v.x<0.?reach.w:reach.z);
    if(d<=0.) v=vec3(0.,-.1,0.); else if(d<1.2){ if(v.y<-.14) v.y=-.14+(v.y+.14)*max(d-.14,.0)/1.06; } else v.y=max(v.y,-.90)+min(v.y+.90,0.)*(d-.90)/.30; }
  return v; }
bool cutOff(){ return vO.x<cutBox.x||vO.x>cutBox.y||vO.z<cutBox.z||vO.z>cutBox.w||vO.y>cutTop.x+cutTop.y*vO.x||vO.y>cutTop.z+cutTop.w*vO.x; }
