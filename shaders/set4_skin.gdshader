// A set 4 pilot's body with its skin re-toned (2026-11-02, the Developer: skin colour choice on the Meshy pilots).
// Meshy paints the skin one flat peach, apart from everything else on the body, so the texels that read as that peach
// (in sRGB: red over green over blue, warm but not orange, not dark) are moved from the sheet's skin colour to the
// chosen one by a ratio, which keeps the texture's own shading. Set4Pilot swaps this in for each body surface.
shader_type spatial;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_disable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap, repeat_disable;  // (glTF: roughness G, metallic B)
uniform bool has_normal = false;
uniform bool has_orm = false;
uniform float roughness = 1.0;
uniform float metallic = 0.0;
uniform vec3 sheet_skin : source_color = vec3(0.98, 0.77, 0.63);  // the peach Meshy draws
uniform vec3 skin : source_color = vec3(0.98, 0.77, 0.63);        // the one chosen
// The irises (tools/blender/pilot_iris_mask.py: a mask per body over its texture) take the chosen eye colour, scaled by
// how bright each texel of the sheet's amber was (the pupil stays dark, the catchlight bright).
uniform sampler2D iris_mask : hint_default_black, filter_nearest, repeat_disable;  // (nearest: its lone texels, smoothed, came out half amber)
uniform bool has_iris = false;
uniform vec3 sheet_iris : source_color = vec3(0.86, 0.52, 0.14);
uniform vec3 eyes : source_color = vec3(0.86, 0.52, 0.14);
// The suit's trim (a mask the size of the texture, masks/<model>_suit.png) takes the chosen suit colour, shaded as it was drawn.
uniform sampler2D suit_mask : hint_default_black, filter_linear_mipmap, repeat_disable;
uniform bool has_suit = false;
uniform vec3 suit : source_color = vec3(1.0);

float skin_weight(vec3 s) {  // s in sRGB
	float rb = s.r - s.b;
	float w = smoothstep(0.50, 0.58, s.r);
	w *= step(s.g, s.r) * step(s.b, s.g);
	w *= smoothstep(0.08, 0.14, rb) * (1.0 - smoothstep(0.43, 0.50, rb));
	w *= smoothstep(0.26, 0.32, min(s.r, min(s.g, s.b)));
	return w;
}

void fragment() {
	vec3 c = texture(albedo_tex, UV).rgb;
	vec3 s = pow(c, vec3(1.0 / 2.2));
	vec3 ratio = skin / max(sheet_skin, vec3(0.01));
	ALBEDO = mix(c, c * ratio, skin_weight(s));
	if (has_iris) {
		float lum = dot(c, vec3(0.2126, 0.7152, 0.0722)) / max(dot(sheet_iris, vec3(0.2126, 0.7152, 0.0722)), 0.01);
		ALBEDO = mix(ALBEDO, eyes * lum, texture(iris_mask, UV).r);
	}
	if (has_suit) {
		vec4 k = texture(suit_mask, UV);
		ALBEDO = mix(ALBEDO, suit * max(c.r, max(c.g, c.b)), min(k.r * k.a * 2.0, 1.0));  // (x2: as set4_suit.gdshader)
	}
	if (has_normal) {
		NORMAL_MAP = texture(normal_tex, UV).rgb;
	}
	if (has_orm) {
		vec4 orm = texture(orm_tex, UV);
		ROUGHNESS = orm.g * roughness;
		METALLIC = orm.b * metallic;
	} else {
		ROUGHNESS = roughness;
		METALLIC = metallic;
	}
}
