// Relief partagé : lecture de la carte de hauteur (2 m par point).
uniform highp sampler2D hauteurs : filter_nearest, repeat_disable;
float haut(vec2 p){ highp vec2 u=clamp(p*.5+512.0,vec2(0.0),vec2(1023.99)); ivec2 i=ivec2(floor(u)); vec2 f=fract(u); float a=texelFetch(hauteurs,i,0).r; float b=texelFetch(hauteurs,i+ivec2(1,0),0).r; float c=texelFetch(hauteurs,i+ivec2(0,1),0).r; float d=texelFetch(hauteurs,i+ivec2(1,1),0).r; return mix(mix(a,b,f.x),mix(c,d,f.x),f.y); }
