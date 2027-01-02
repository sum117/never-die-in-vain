// A set 4 pilot's hair in a colour of its own (2026-11-02, the Developer: "check the best girls have correct hair
// styles and coloration": Zero wing's crimson, silver-white and black on the stock styles). Each texel's brightness,
// over the hair texture's mean (base_lum), sets how bright the chosen colour is there: the strands' light and shade
// kept, the hue the look's. `contrast` < 1 eases it, so a dark style lifted to silver doesn't blow out.
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_disable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap, repeat_disable;  // (glTF: roughness G, metallic B)
uniform bool has_normal = false;
uniform bool has_orm = false;
uniform float roughness = 1.0;
uniform float metallic = 0.0;
uniform vec3 hair : source_color = vec3(0.23, 0.16, 0.13);
uniform float base_lum = 0.05;
uniform float contrast = 0.7;
#ifdef CUT_OUT
uniform float cut = 0.5;  // (the texture's alpha below which there's no hair)
#endif

void fragment() {
	vec4 t = texture(albedo_tex, UV);
	vec3 c = t.rgb;
#ifdef CUT_OUT
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = cut;
#endif
	float k = dot(c, vec3(0.2126, 0.7152, 0.0722)) / max(base_lum, 0.002);
	// Very bright flecks in the dark styles are bits of the source scalp baked into the strands.
	if (base_lum < 0.075 && k > 5.0) {
		k = 0.85;
	}
	ALBEDO = min(hair * pow(k, contrast), vec3(1.0));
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
