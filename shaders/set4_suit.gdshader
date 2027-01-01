// A set 4 pilot's "suit*" mesh (the hardsuit on its palette texture) with its trim and lights in the pilot's suit colour:
// where the mask is white, as bright as they were drawn. Everything else stays the glTF material's (both sides drawn).
// Set4Pilot.set_suit swaps this in; the suits painted on the body go through set4_skin.gdshader.
shader_type spatial;
render_mode cull_disabled;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap, repeat_enable;  // (glTF: roughness G, metallic B)
uniform sampler2D glow_tex : source_color, hint_default_black, filter_linear_mipmap, repeat_enable;
uniform sampler2D suit_mask : hint_default_black, filter_linear_mipmap, repeat_enable;
uniform bool has_normal = false;
uniform bool has_orm = false;
uniform bool has_suit = false;
uniform float roughness = 1.0;
uniform float metallic = 0.0;
uniform vec3 albedo : source_color = vec3(1.0);
uniform vec3 glow_mul = vec3(0.0);  // (the glow: texture x glow_mul + glow_add, both linear)
uniform vec3 glow_add = vec3(0.0);
uniform vec3 suit : source_color = vec3(1.0);

vec3 in_suit(vec3 c, float m) {
	return mix(c, suit * max(c.r, max(c.g, c.b)), m);
}

void fragment() {
	float m = has_suit ? min(texture(suit_mask, UV).r * 2.0, 1.0) : 0.0;  // (x2: from afar a thin line is half mask, and its old colour showed)
	ALBEDO = in_suit(texture(albedo_tex, UV).rgb * albedo, m);
	if (has_normal) {
		NORMAL_MAP = texture(normal_tex, UV).rgb;
	}
	vec4 orm = has_orm ? texture(orm_tex, UV) : vec4(1.0);
	ROUGHNESS = orm.g * roughness;
	METALLIC = orm.b * metallic;
	EMISSION = in_suit(texture(glow_tex, UV).rgb * glow_mul + glow_add, m);
}
