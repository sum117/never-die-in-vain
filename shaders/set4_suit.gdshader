// A set 4 pilot's "suit*" mesh (the hardsuit on its palette texture) with its trim and lights in the pilot's suit colour: where
// the mask is white, shaded as they were drawn. Everywhere else it draws what the model's own material draws: Set4Pilot.
// _suit_material makes one of these per kind of material (its filter, repeat, culling and cutouts are the defines), and leaves
// a material alone that has more to it. The suits painted on the body go through set4_skin.gdshader.
#ifndef FILTER
#define FILTER filter_linear_mipmap
#define REPEAT repeat_enable
#define CULL cull_back
#endif
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, CULL;

uniform sampler2D albedo_tex : source_color, FILTER, REPEAT;
uniform sampler2D normal_tex : hint_normal, FILTER, REPEAT;
uniform sampler2D orm_tex : hint_default_white, FILTER, REPEAT;  // (glTF: roughness G, metallic B)
uniform sampler2D glow_tex : source_color, hint_default_black, FILTER, REPEAT;
uniform sampler2D suit_mask : hint_default_black, FILTER, REPEAT;
uniform bool has_normal = false;
uniform bool has_orm = false;
uniform float normal_scale = 1.0;
uniform float roughness = 1.0;
uniform float metallic = 0.0;
uniform float cutoff = 0.5;
uniform vec4 albedo : source_color = vec4(1.0);
uniform vec3 glow_mul = vec3(0.0);  // (the glow: texture x glow_mul + glow_add, both linear)
uniform vec3 glow_add = vec3(0.0);
uniform vec3 suit : source_color = vec3(1.0);

vec3 in_suit(vec3 c, float m) {
	return mix(c, suit * max(c.r, max(c.g, c.b)), m);
}

void fragment() {
	vec4 k = texture(suit_mask, UV);
	float m = min(k.r * k.a * 2.0, 1.0);  // (x2: from afar a thin line is half mask, and its old colour showed)
	vec4 c = texture(albedo_tex, UV) * albedo;
	ALBEDO = in_suit(c.rgb, m);
#ifdef CUTOUT
	ALPHA = c.a;
	ALPHA_SCISSOR_THRESHOLD = cutoff;
#endif
	if (has_normal) {
		NORMAL_MAP = texture(normal_tex, UV).rgb;
		NORMAL_MAP_DEPTH = normal_scale;
	}
	vec4 orm = has_orm ? texture(orm_tex, UV) : vec4(1.0);
	ROUGHNESS = orm.g * roughness;
	METALLIC = orm.b * metallic;
	EMISSION = in_suit(texture(glow_tex, UV).rgb * glow_mul + glow_add, m);
}
