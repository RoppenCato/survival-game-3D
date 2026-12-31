/* No two smokes are alike (Robin, 2026-12-31: "They all look the same coming from the houses"). Each fire has four chances of its own out of one number, and out of them how high its smoke stands and how fast it rises, how broad it
   is, how far it leans, what is burnt (dry wood blue and thin, damp wood pale, turf brown); and it is not the same for long: stoked and dying down over minutes, let out in clouds or evenly.
   What a cloud of it is like was settled when it left the roof, and goes up with it. Used by smoke.gdshader and plume.gdshader. */
vec4 fireOf(float own){ return fract(own*vec4(7.13,13.71,29.37,61.13)+vec4(.11,.37,.71,.19)); }
/* born: when it left the fire, in seconds. How thick, 0..1.7 */
float letOut(vec4 m,float born){
  float slow=.5+.5*sin(born*mix(.021,.055,m.z)+m.w*44.), clouds=.5+.5*sin(born*mix(.38,.95,m.w)+m.x*30.+1.7*sin(born*.21+m.y*20.));
  return mix(1.,.18+clouds*1.45,smoothstep(.25,.85,m.w))*mix(.62,1.35,slow);
}
/* which way it was blown as it came out: a column winds upward and is never a straight one */
vec2 windsOf(vec4 m,float born){ return vec2(sin(born*.55+m.y*50.)+.28*sin(born*1.31+m.z*9.),cos(born*.47+m.x*50.)+.28*cos(born*1.13+m.w*7.)); }
vec3 burntOf(vec4 m){ return mix(mix(vec3(.74,.80,.94),vec3(1.04,1.02,.98),smoothstep(.2,.7,m.y)),vec3(.88,.76,.63),smoothstep(.72,.95,m.y))*mix(.80,1.04,m.z); }
/* so much of it there is at this time of the day: the pots are on in the morning and towards evening, and in between some hearths are hardly kept in */
float keptIn(vec4 m,float busy){ return mix(.50,1.,smoothstep(m.x*.8-.12,m.x*.8+.16,busy)); }
