shader_type spatial;
render_mode unshaded, cull_disabled;
// Yeux de l'Umna : lumière blanche pure, le symbiote s'écarte autour (voir umna.gdshader).
uniform float force = 5.0;
void fragment(){ ALBEDO=vec3(1.0,.95,.90)*force; }
