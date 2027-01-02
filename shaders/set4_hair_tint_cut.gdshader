// The same dye (set4_hair_tint.gdshaderinc) for a mod's hair cards, whose locks are cut out by the texture's alpha.
shader_type spatial;
render_mode cull_disabled;
#define CUT_OUT

#include "res://shaders/set4_hair_tint.gdshaderinc"
