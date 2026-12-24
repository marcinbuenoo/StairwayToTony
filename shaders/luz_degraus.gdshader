shader_type canvas_item;

uniform int degraus : hint_range(1, 8) = 4;

void light() {
	float forca = max(LIGHT_COLOR.r, max(LIGHT_COLOR.g, LIGHT_COLOR.b));
	float nivel = ceil(forca * float(degraus)) / float(degraus);
	vec3 cor = LIGHT_COLOR.rgb / max(forca, 0.001);
	LIGHT = vec4(cor * nivel * COLOR.rgb * LIGHT_ENERGY, LIGHT_COLOR.a);
}
