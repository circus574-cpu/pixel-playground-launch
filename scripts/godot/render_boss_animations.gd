extends SceneTree
## High-quality 3D boss animation renderer for Godot 4.6.3 (OpenGL3).
## Loads Meshy PBR .glb models, preserves full Albedo/Normal/Metallic/Roughness textures,
## applies anatomically tailored 3D vertex-rigged animation shaders per boss archetype,
## and renders 6 full animation clips (idle, walk, attack, skill, hit, death) x 8 isometric directions.
##
## Usage:
##   xvfb-run -a -s "-screen 0 512x512x24" godot --rendering-driver opengl3 \
##     --path ports/godot-isometric-world --script ../../scripts/godot/render_boss_animations.gd

const GLB_DIR := "/tmp/boss_glbs"
const OUT_DIR := "/tmp/boss_anim_frames"
const FRAME_SIZE := 192

const DIRECTIONS := ["down", "down-left", "left", "up-left", "up", "up-right", "right", "down-right"]

const CLIPS := [
	{"name": "idle", "frames": 6, "fps": 8.0, "loop": true},
	{"name": "walk", "frames": 8, "fps": 12.0, "loop": true},
	{"name": "attack", "frames": 6, "fps": 12.0, "loop": false},
	{"name": "skill", "frames": 8, "fps": 12.0, "loop": false},
	{"name": "hit", "frames": 4, "fps": 10.0, "loop": false},
	{"name": "death", "frames": 6, "fps": 10.0, "loop": false},
]

const BOSS_CONFIGS := {
	"pyrrhax":           {"arch": 0, "rim": Color(1.0, 0.38, 0.12), "em": Color(1.0, 0.36, 0.06), "ortho_mul": 1.24},
	"aurelith":          {"arch": 1, "rim": Color(0.50, 0.88, 1.0), "em": Color(0.38, 0.86, 1.0), "ortho_mul": 1.24},
	"ygdrasha":          {"arch": 2, "rim": Color(0.36, 0.96, 0.44), "em": Color(0.52, 0.96, 0.24), "ortho_mul": 1.24},
	"hydra-rdzen":       {"arch": 3, "rim": Color(0.24, 0.86, 1.0), "em": Color(0.16, 0.86, 1.0), "ortho_mul": 1.22},
	"thorgar":           {"arch": 4, "rim": Color(0.96, 0.62, 0.24), "em": Color(1.0, 0.48, 0.14), "ortho_mul": 1.24},
	"kharzul":           {"arch": 5, "rim": Color(1.0, 0.32, 0.12), "em": Color(1.0, 0.30, 0.06), "ortho_mul": 1.24},
	"arbiter-zero":      {"arch": 5, "rim": Color(0.28, 0.84, 1.0), "em": Color(0.18, 0.84, 1.0), "ortho_mul": 1.22},
	"arcykaplan-pustki": {"arch": 6, "rim": Color(0.76, 0.34, 1.0), "em": Color(0.68, 0.24, 1.0), "ortho_mul": 1.24},
}

const DEFORM_SHADER_CODE := """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform bool has_albedo = false;
uniform vec4 albedo_col : source_color = vec4(1.0);
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap;
uniform bool has_normal = false;
uniform sampler2D orm_tex : filter_linear_mipmap;
uniform bool has_orm = false;
uniform float metallic_val = 0.0;
uniform float roughness_val = 0.72;

uniform int archetype = 5;
uniform int clip_id = 0; // 0=idle 1=walk 2=attack 3=skill 4=hit 5=death
uniform float phase = 0.0; // [0..1]
uniform vec3 bb_min = vec3(-1.0);
uniform vec3 bb_max = vec3(1.0);
uniform vec3 em_color = vec3(1.0, 0.45, 0.12);
uniform float em_boost = 0.0;

varying float v_em_mask;

vec3 rot_x(vec3 v, float a) {
	float c = cos(a); float s = sin(a);
	return vec3(v.x, v.y * c - v.z * s, v.y * s + v.z * c);
}
vec3 rot_y(vec3 v, float a) {
	float c = cos(a); float s = sin(a);
	return vec3(v.x * c + v.z * s, v.y, -v.x * s + v.z * c);
}
vec3 rot_z(vec3 v, float a) {
	float c = cos(a); float s = sin(a);
	return vec3(v.x * c - v.y * s, v.x * s + v.y * c, v.z);
}

vec3 pivot_rot_x(vec3 p, vec3 piv, float a, float w) {
	return mix(p, piv + rot_x(p - piv, a), w);
}
vec3 pivot_rot_y(vec3 p, vec3 piv, float a, float w) {
	return mix(p, piv + rot_y(p - piv, a), w);
}
vec3 pivot_rot_z(vec3 p, vec3 piv, float a, float w) {
	return mix(p, piv + rot_z(p - piv, a), w);
}

void vertex() {
	vec3 p = VERTEX;
	vec3 sz = max(bb_max - bb_min, vec3(0.001));
	vec3 mid = (bb_min + bb_max) * 0.5;
	vec3 hsz = sz * 0.5;
	float nx = clamp((p.x - mid.x) / hsz.x, -1.0, 1.0);
	float ny = clamp((p.y - bb_min.y) / sz.y, 0.0, 1.0);
	float nz = clamp((p.z - mid.z) / hsz.z, -1.0, 1.0); // +1 = front, -1 = back

	float tau = 6.2831853;
	float s1 = sin(phase * tau);
	float c1 = cos(phase * tau);
	float s2 = sin(phase * tau * 2.0);
	float arc = sin(phase * 3.14159265); // 0 -> 1 -> 0
	float ease_out = 1.0 - pow(1.0 - phase, 2.2);
	float wind_strike = (phase < 0.38)
		? -sin((phase / 0.38) * 1.570796)
		: sin(((phase - 0.38) / 0.62) * 3.14159265) * 1.35;

	v_em_mask = 0.0;

	if (archetype == 0) {
		// PYRRAX: Winged volcanic dragon (+Z front, huge side wings, tail -Z)
		float w_wing = smoothstep(0.20, 0.42, abs(nx)) * smoothstep(0.22, 0.46, ny);
		float w_tip = smoothstep(0.55, 0.96, abs(nx)) * w_wing;
		float w_head = smoothstep(0.18, 0.56, nz) * smoothstep(0.32, 0.62, ny);
		float w_tail = smoothstep(-0.18, -0.72, nz);
		float w_leg = 1.0 - smoothstep(0.26, 0.46, ny);
		float side_s = (nx >= 0.0) ? 1.0 : -1.0;
		vec3 wing_piv = vec3(mid.x + side_s * hsz.x * 0.22, bb_min.y + sz.y * 0.56, mid.z + hsz.z * 0.05);
		vec3 neck_piv = vec3(mid.x, bb_min.y + sz.y * 0.46, mid.z + hsz.z * 0.22);

		if (clip_id == 0) { // idle
			p.y += s1 * 0.025 * sz.y * smoothstep(0.15, 0.65, ny);
			p = pivot_rot_z(p, wing_piv, side_s * (0.14 + 0.22 * s1), w_wing);
			p = pivot_rot_z(p, wing_piv, side_s * 0.14 * c1, w_tip);
			p = pivot_rot_x(p, neck_piv, -0.08 * s1, w_head);
			p.x += sin(phase * tau - nz * 3.0) * 0.09 * hsz.x * w_tail;
		} else if (clip_id == 1) { // walk
			float w_fl = w_leg * smoothstep(0.0, 0.25, nz) * smoothstep(0.0, -0.25, nx);
			float w_fr = w_leg * smoothstep(0.0, 0.25, nz) * smoothstep(0.0, 0.25, nx);
			float w_bl = w_leg * smoothstep(0.0, -0.25, nz) * smoothstep(0.0, -0.25, nx);
			float w_br = w_leg * smoothstep(0.0, -0.25, nz) * smoothstep(0.0, 0.25, nx);
			p.z += s1 * 0.14 * hsz.z * (w_fl + w_br - w_fr - w_bl);
			p.y += max(0.0, c1) * 0.09 * sz.y * (w_fl + w_br) + max(0.0, -c1) * 0.09 * sz.y * (w_fr + w_bl);
			p.y += abs(s1) * 0.045 * sz.y * smoothstep(0.25, 0.65, ny);
			p = pivot_rot_z(p, wing_piv, side_s * (0.24 * s1), w_wing);
			p.x += sin(phase * tau - nz * 3.4) * 0.14 * hsz.x * w_tail;
		} else if (clip_id == 2) { // attack: fierce bite/breath lunge + proud wing thrust
			p = pivot_rot_x(p, neck_piv, wind_strike * 0.34, w_head);
			p.z += max(0.0, wind_strike) * 0.22 * hsz.z * smoothstep(0.20, 0.70, ny);
			p = pivot_rot_z(p, wing_piv, side_s * (0.36 * wind_strike + 0.14), w_wing);
			p = pivot_rot_y(p, wing_piv, side_s * 0.12 * wind_strike, w_wing);
			v_em_mask = max(0.0, wind_strike) * smoothstep(0.25, 0.75, nz);
		} else if (clip_id == 3) { // skill: rear up + full volcanic wing spread + magma glow
			vec3 rear_piv = vec3(mid.x, bb_min.y + sz.y * 0.25, mid.z - hsz.z * 0.25);
			p = pivot_rot_x(p, rear_piv, -0.44 * arc, smoothstep(0.16, 0.55, ny));
			p = pivot_rot_z(p, wing_piv, side_s * (0.68 * arc), w_wing);
			p = pivot_rot_x(p, neck_piv, -0.35 * arc, w_head);
			v_em_mask = arc * (0.45 + 0.55 * smoothstep(0.25, 0.85, ny));
		} else if (clip_id == 4) { // hit
			p.z -= arc * 0.16 * hsz.z * smoothstep(0.20, 0.75, ny);
			p = pivot_rot_x(p, neck_piv, -0.30 * arc, w_head);
			p = pivot_rot_z(p, wing_piv, side_s * 0.28 * arc, w_wing);
		} else { // death
			vec3 base_piv = vec3(mid.x, bb_min.y + sz.y * 0.15, mid.z);
			p = pivot_rot_z(p, wing_piv, -side_s * 0.62 * ease_out, w_wing);
			p = pivot_rot_x(p, neck_piv, 0.52 * ease_out, w_head);
			p.y = mix(p.y, bb_min.y + (p.y - bb_min.y) * 0.42, ease_out);
			p = pivot_rot_z(p, base_piv, 0.45 * ease_out, 1.0);
		}
	} else if (archetype == 1) {
		// AURELITH: Celestial eastern serpent dragon (undulating sine body + floating coils)
		float w_head = smoothstep(0.55, 0.88, ny) * smoothstep(-0.1, 0.5, nz);
		if (clip_id == 0) {
			p.x += sin(phase * tau + ny * 5.2) * 0.11 * hsz.x;
			p.z += cos(phase * tau + ny * 4.4) * 0.08 * hsz.z;
			p.y += s1 * 0.06 * sz.y;
		} else if (clip_id == 1) {
			p.x += sin(phase * tau + ny * 6.5) * 0.18 * hsz.x;
			p.z += cos(phase * tau + ny * 5.5) * 0.12 * hsz.z;
			p.y += s2 * 0.05 * sz.y + 0.04 * sz.y;
		} else if (clip_id == 2) {
			p.z += wind_strike * 0.30 * hsz.z * smoothstep(0.32, 0.90, ny);
			p.x += sin(phase * tau + ny * 5.0) * 0.14 * hsz.x;
			p.y += arc * 0.06 * sz.y * w_head;
			v_em_mask = max(0.0, wind_strike) * w_head;
		} else if (clip_id == 3) {
			p.y += arc * 0.14 * sz.y;
			p = pivot_rot_y(p, mid, sin(phase * tau) * 0.42 * (ny - 0.35), 1.0);
			p.x += sin(phase * tau * 2.0 + ny * 7.0) * 0.14 * hsz.x;
			v_em_mask = arc * 0.92;
		} else if (clip_id == 4) {
			p.z -= arc * 0.18 * hsz.z;
			p.x += arc * 0.12 * hsz.x * sin(ny * 6.0);
		} else {
			p.y = mix(p.y, bb_min.y + (p.y - bb_min.y) * 0.28, ease_out);
			p.x += ease_out * 0.22 * hsz.x * sin(ny * 4.0);
		}
	} else if (archetype == 2) {
		// YGDRASHA: Ancient forest mother (anchored roots, whipping side vines, blooming crown)
		float w_above = smoothstep(0.16, 0.36, ny);
		float side_s = (nx >= 0.0) ? 1.0 : -1.0;
		float w_vine = smoothstep(0.24, 0.46, abs(nx)) * smoothstep(0.20, 0.42, ny) * (1.0 - smoothstep(0.72, 0.88, ny));
		float w_flower = smoothstep(0.62, 0.82, ny);
		vec3 trunk_piv = vec3(mid.x, bb_min.y + sz.y * 0.22, mid.z);
		vec3 vine_piv = vec3(mid.x + side_s * hsz.x * 0.24, bb_min.y + sz.y * 0.56, mid.z);

		if (clip_id == 0) {
			p = pivot_rot_z(p, trunk_piv, s1 * 0.07, w_above);
			p = pivot_rot_z(p, vine_piv, side_s * (0.14 + 0.20 * sin(phase * tau + side_s * 1.4)), w_vine);
			p.z += sin(phase * tau + side_s * 1.4) * 0.12 * hsz.z * w_vine;
			vec2 fl_d = (p.xz - mid.xz) * (1.0 + 0.06 * s1);
			p.xz = mix(p.xz, mid.xz + fl_d, w_flower);
		} else if (clip_id == 1) {
			p = pivot_rot_z(p, trunk_piv, s1 * 0.12, w_above);
			p = pivot_rot_y(p, trunk_piv, c1 * 0.16, w_above);
			p = pivot_rot_z(p, vine_piv, side_s * 0.28 * s1, w_vine);
			p.z += sin(phase * tau + side_s * 3.14) * 0.18 * hsz.z * w_vine;
		} else if (clip_id == 2) { // attack: alternating violent vine whip forward!
			p = pivot_rot_y(p, trunk_piv, wind_strike * 0.24, w_above);
			p = pivot_rot_x(p, vine_piv, wind_strike * 0.72, w_vine);
			p.z += max(0.0, wind_strike) * 0.36 * hsz.z * w_vine;
			p = pivot_rot_x(p, trunk_piv, wind_strike * 0.16, w_flower);
			v_em_mask = max(0.0, wind_strike) * (w_vine + w_flower * 0.6);
		} else if (clip_id == 3) { // skill: radiant flower bloom expansion!
			p.y += arc * 0.08 * sz.y * w_above;
			vec2 fl_exp = (p.xz - mid.xz) * (1.0 + 0.36 * arc);
			p.xz = mix(p.xz, mid.xz + fl_exp, w_flower);
			p = pivot_rot_z(p, vine_piv, side_s * 0.56 * arc, w_vine);
			v_em_mask = arc * (0.35 + 0.65 * w_flower);
		} else if (clip_id == 4) {
			p = pivot_rot_x(p, trunk_piv, -0.24 * arc, w_above);
			p = pivot_rot_z(p, vine_piv, side_s * 0.30 * arc, w_vine);
		} else {
			p = pivot_rot_x(p, trunk_piv, 0.62 * ease_out, w_above);
			p = pivot_rot_z(p, vine_piv, -side_s * 0.55 * ease_out, w_vine);
			p.y = mix(p.y, bb_min.y + (p.y - bb_min.y) * 0.40, ease_out * w_above);
		}
	} else if (archetype == 3) {
		// HYDRA-RDZEN: Mechanical 3-headed hydra on hex platform
		float w_up = smoothstep(0.24, 0.44, ny);
		float w_L = smoothstep(-0.10, -0.32, nx) * w_up;
		float w_R = smoothstep(0.10, 0.32, nx) * w_up;
		float w_C = (1.0 - smoothstep(0.12, 0.34, abs(nx))) * w_up;
		vec3 piv_L = vec3(mid.x - hsz.x * 0.34, bb_min.y + sz.y * 0.34, mid.z);
		vec3 piv_C = vec3(mid.x,                bb_min.y + sz.y * 0.34, mid.z);
		vec3 piv_R = vec3(mid.x + hsz.x * 0.34, bb_min.y + sz.y * 0.34, mid.z);

		if (clip_id == 0) {
			p = pivot_rot_x(p, piv_L, sin(phase * tau) * 0.16, w_L);
			p = pivot_rot_y(p, piv_L, cos(phase * tau) * 0.22, w_L);
			p = pivot_rot_x(p, piv_C, sin(phase * tau + 2.1) * 0.18, w_C);
			p = pivot_rot_z(p, piv_C, cos(phase * tau + 2.1) * 0.12, w_C);
			p = pivot_rot_x(p, piv_R, sin(phase * tau + 4.2) * 0.16, w_R);
			p = pivot_rot_y(p, piv_R, cos(phase * tau + 4.2) * 0.22, w_R);
		} else if (clip_id == 1) {
			p.y += abs(s1) * 0.04 * sz.y;
			p = pivot_rot_x(p, piv_L, sin(phase * tau) * 0.24, w_L);
			p = pivot_rot_x(p, piv_C, sin(phase * tau + 2.1) * 0.26, w_C);
			p = pivot_rot_x(p, piv_R, sin(phase * tau + 4.2) * 0.24, w_R);
		} else if (clip_id == 2) { // attack: center head strikes deep, side heads snap!
			p = pivot_rot_x(p, piv_C, wind_strike * 0.56, w_C);
			p.z += max(0.0, wind_strike) * 0.34 * hsz.z * w_C;
			p = pivot_rot_x(p, piv_L, sin(phase * tau) * 0.36, w_L);
			p = pivot_rot_x(p, piv_R, -sin(phase * tau) * 0.36, w_R);
			v_em_mask = max(0.0, wind_strike) * w_up;
		} else if (clip_id == 3) { // skill: all 3 heads rise & fan out + plasma overdrive
			p = pivot_rot_x(p, piv_C, -0.38 * arc, w_C);
			p = pivot_rot_z(p, piv_L, -0.34 * arc, w_L);
			p = pivot_rot_z(p, piv_R,  0.34 * arc, w_R);
			p.y += arc * 0.10 * sz.y * w_up;
			v_em_mask = arc * (0.4 + 0.6 * w_up);
		} else if (clip_id == 4) {
			p = pivot_rot_x(p, piv_C, -0.32 * arc, w_up);
			p.z -= arc * 0.12 * hsz.z * w_up;
		} else {
			p = pivot_rot_x(p, piv_C, 0.78 * ease_out, w_C);
			p = pivot_rot_z(p, piv_L, -0.70 * ease_out, w_L);
			p = pivot_rot_z(p, piv_R,  0.70 * ease_out, w_R);
			p.y = mix(p.y, bb_min.y + (p.y - bb_min.y) * 0.45, ease_out * w_up);
		}
	} else if (archetype == 4) {
		// THORGAR: Giant quadruped alpha wolf (+Z head, -Z tail, 4 legs below ny=0.48)
		float w_leg = 1.0 - smoothstep(0.34, 0.54, ny);
		float w_fl = w_leg * smoothstep(0.0, 0.25, nz) * smoothstep(0.0, -0.18, nx);
		float w_fr = w_leg * smoothstep(0.0, 0.25, nz) * smoothstep(0.0,  0.18, nx);
		float w_bl = w_leg * smoothstep(0.0, -0.25, nz) * smoothstep(0.0, -0.18, nx);
		float w_br = w_leg * smoothstep(0.0, -0.25, nz) * smoothstep(0.0,  0.18, nx);
		float w_head = smoothstep(0.28, 0.66, nz) * smoothstep(0.36, 0.65, ny);
		float w_tail = smoothstep(-0.34, -0.76, nz);
		vec3 fl_piv = vec3(mid.x - hsz.x * 0.22, bb_min.y + sz.y * 0.52, mid.z + hsz.z * 0.34);
		vec3 fr_piv = vec3(mid.x + hsz.x * 0.22, bb_min.y + sz.y * 0.52, mid.z + hsz.z * 0.34);
		vec3 bl_piv = vec3(mid.x - hsz.x * 0.22, bb_min.y + sz.y * 0.52, mid.z - hsz.z * 0.34);
		vec3 br_piv = vec3(mid.x + hsz.x * 0.22, bb_min.y + sz.y * 0.52, mid.z - hsz.z * 0.34);
		vec3 neck_piv = vec3(mid.x, bb_min.y + sz.y * 0.58, mid.z + hsz.z * 0.30);

		if (clip_id == 0) {
			p.y += s1 * 0.03 * sz.y * smoothstep(0.25, 0.70, ny);
			p = pivot_rot_x(p, neck_piv, -0.10 * s1, w_head);
			p.x += s1 * 0.14 * hsz.x * w_tail;
		} else if (clip_id == 1) { // quadruped trot/gallop
			p = pivot_rot_x(p, fl_piv,  0.48 * s1, w_fl);
			p = pivot_rot_x(p, br_piv,  0.48 * s1, w_br);
			p = pivot_rot_x(p, fr_piv, -0.48 * s1, w_fr);
			p = pivot_rot_x(p, bl_piv, -0.48 * s1, w_bl);
			p.y += abs(c1) * 0.06 * sz.y * smoothstep(0.30, 0.70, ny);
			p = pivot_rot_x(p, neck_piv, 0.10 * c1, w_head);
			p.x += s1 * 0.16 * hsz.x * w_tail;
		} else if (clip_id == 2) { // predatory lunge & bite
			vec3 body_piv = vec3(mid.x, bb_min.y + sz.y * 0.42, mid.z - hsz.z * 0.18);
			p = pivot_rot_x(p, body_piv, -0.26 * wind_strike, smoothstep(0.22, 0.55, ny));
			p.z += max(0.0, wind_strike) * 0.28 * hsz.z;
			p.y += max(0.0, wind_strike) * 0.12 * sz.y * smoothstep(0.0, 0.5, nz);
			p = pivot_rot_x(p, fl_piv, -0.62 * max(0.0, wind_strike), w_fl);
			p = pivot_rot_x(p, fr_piv, -0.62 * max(0.0, wind_strike), w_fr);
			v_em_mask = max(0.0, wind_strike) * w_head;
		} else if (clip_id == 3) { // alpha howl!
			vec3 rear_piv = vec3(mid.x, bb_min.y + sz.y * 0.32, mid.z - hsz.z * 0.28);
			p = pivot_rot_x(p, rear_piv, -0.34 * arc, smoothstep(0.18, 0.52, ny));
			p = pivot_rot_x(p, neck_piv, -0.52 * arc, w_head);
			v_em_mask = arc * 0.85;
		} else if (clip_id == 4) {
			p.z -= arc * 0.18 * hsz.z;
			p = pivot_rot_x(p, neck_piv, -0.28 * arc, w_head);
		} else {
			vec3 base_piv = vec3(mid.x, bb_min.y + sz.y * 0.20, mid.z);
			p = pivot_rot_z(p, base_piv, 1.32 * ease_out, 1.0);
			p.y -= 0.14 * sz.y * ease_out;
		}
	} else if (archetype == 5) {
		// KHARZUL & ARBITER-ZERO: Heavy humanoid warrior / mech colossus
		float w_upper = smoothstep(0.42, 0.56, ny);
		float w_leg_L = (1.0 - smoothstep(0.42, 0.54, ny)) * smoothstep(0.02, -0.14, nx);
		float w_leg_R = (1.0 - smoothstep(0.42, 0.54, ny)) * smoothstep(-0.02, 0.14, nx);
		float w_arm_L = smoothstep(-0.24, -0.44, nx) * smoothstep(0.36, 0.54, ny) * (1.0 - smoothstep(0.84, 0.96, ny));
		float w_arm_R = smoothstep( 0.24,  0.44, nx) * smoothstep(0.36, 0.54, ny) * (1.0 - smoothstep(0.84, 0.96, ny));
		float w_head  = smoothstep(0.76, 0.88, ny) * (1.0 - smoothstep(0.24, 0.44, abs(nx)));

		vec3 waist_piv = vec3(mid.x, bb_min.y + sz.y * 0.48, mid.z);
		vec3 hip_L = vec3(mid.x - hsz.x * 0.20, bb_min.y + sz.y * 0.48, mid.z);
		vec3 hip_R = vec3(mid.x + hsz.x * 0.20, bb_min.y + sz.y * 0.48, mid.z);
		vec3 sh_L  = vec3(mid.x - hsz.x * 0.34, bb_min.y + sz.y * 0.78, mid.z);
		vec3 sh_R  = vec3(mid.x + hsz.x * 0.34, bb_min.y + sz.y * 0.78, mid.z);

		if (clip_id == 0) { // heavy battle breathing & stance
			p.y += s1 * 0.024 * sz.y * w_upper;
			p = pivot_rot_z(p, sh_L, -0.08 * s1, w_arm_L);
			p = pivot_rot_z(p, sh_R,  0.08 * s1, w_arm_R);
			p = pivot_rot_x(p, waist_piv, 0.05 * s1, w_upper);
		} else if (clip_id == 1) { // heavy colossus stride!
			p = pivot_rot_x(p, hip_L,  0.44 * s1, w_leg_L);
			p = pivot_rot_x(p, hip_R, -0.44 * s1, w_leg_R);
			p.y += max(0.0, c1) * 0.06 * sz.y * w_leg_L + max(0.0, -c1) * 0.06 * sz.y * w_leg_R;
			p = pivot_rot_y(p, waist_piv, -0.22 * s1, w_upper);
			p = pivot_rot_x(p, waist_piv, 0.10, w_upper);
			p = pivot_rot_x(p, sh_L, -0.52 * s1, w_arm_L);
			p = pivot_rot_x(p, sh_R,  0.52 * s1, w_arm_R);
			p.y += abs(c1) * 0.045 * sz.y * w_upper;
		} else if (clip_id == 2) { // colossal heavy cleave / punch!
			p = pivot_rot_y(p, waist_piv, -0.46 * wind_strike, w_upper);
			p = pivot_rot_x(p, waist_piv,  0.26 * wind_strike, w_upper);
			p = pivot_rot_x(p, sh_R, -1.05 * wind_strike - 0.25, w_arm_R);
			p = pivot_rot_z(p, sh_R, -0.22 * arc, w_arm_R);
			p = pivot_rot_x(p, sh_L,  0.34 * wind_strike, w_arm_L);
			p.z += max(0.0, wind_strike) * 0.20 * hsz.z * w_upper;
			v_em_mask = max(0.0, wind_strike) * (w_arm_R + 0.35 * w_upper);
		} else if (clip_id == 3) { // ground slam / plasma overload!
			float slam = (phase < 0.48)
				? -sin((phase / 0.48) * 1.570796)
				: sin(((phase - 0.48) / 0.52) * 3.14159265) * 1.15;
			p = pivot_rot_x(p, waist_piv, 0.36 * slam, w_upper);
			p = pivot_rot_x(p, sh_L, -1.25 * (1.0 - max(0.0, slam)) * arc - 0.35 * max(0.0, slam), w_arm_L);
			p = pivot_rot_x(p, sh_R, -1.25 * (1.0 - max(0.0, slam)) * arc - 0.35 * max(0.0, slam), w_arm_R);
			p = pivot_rot_z(p, sh_L,  0.34 * arc, w_arm_L);
			p = pivot_rot_z(p, sh_R, -0.34 * arc, w_arm_R);
			p.y += max(0.0, -slam) * 0.08 * sz.y;
			v_em_mask = arc * (0.45 + 0.55 * w_upper);
		} else if (clip_id == 4) { // hit stagger
			p = pivot_rot_x(p, waist_piv, -0.34 * arc, w_upper);
			p = pivot_rot_x(p, sh_L, 0.24 * arc, w_arm_L);
			p = pivot_rot_x(p, sh_R, 0.24 * arc, w_arm_R);
			p.z -= arc * 0.14 * hsz.z;
		} else { // death collapse backward
			vec3 feet_piv = vec3(mid.x, bb_min.y + sz.y * 0.08, mid.z);
			p = pivot_rot_x(p, waist_piv, -0.35 * ease_out, w_upper);
			p = pivot_rot_z(p, sh_L,  0.42 * ease_out, w_arm_L);
			p = pivot_rot_z(p, sh_R, -0.42 * ease_out, w_arm_R);
			p = pivot_rot_x(p, feet_piv, -1.40 * ease_out, 1.0);
			p.y += 0.06 * sz.y * ease_out;
		}
	} else {
		// ARCYKAPLAN-PUSTKI: Floating void sorcerer (billowing robes + casting arms)
		float w_robe = 1.0 - smoothstep(0.18, 0.52, ny);
		float w_upper = smoothstep(0.45, 0.62, ny);
		float w_arm_L = smoothstep(-0.24, -0.46, nx) * smoothstep(0.42, 0.58, ny) * (1.0 - smoothstep(0.80, 0.94, ny));
		float w_arm_R = smoothstep( 0.24,  0.46, nx) * smoothstep(0.42, 0.58, ny) * (1.0 - smoothstep(0.80, 0.94, ny));
		vec3 waist_piv = vec3(mid.x, bb_min.y + sz.y * 0.50, mid.z);
		vec3 sh_L = vec3(mid.x - hsz.x * 0.30, bb_min.y + sz.y * 0.74, mid.z);
		vec3 sh_R = vec3(mid.x + hsz.x * 0.30, bb_min.y + sz.y * 0.74, mid.z);

		// Constant ethereal robe billowing
		p.x += sin(phase * tau + ny * 6.0) * 0.07 * hsz.x * w_robe;
		p.z += cos(phase * tau + ny * 5.0) * 0.07 * hsz.z * w_robe;

		if (clip_id == 0) {
			p.y += (0.04 + 0.04 * s1) * sz.y;
			p = pivot_rot_z(p, sh_L,  0.12 * s1, w_arm_L);
			p = pivot_rot_z(p, sh_R, -0.12 * s1, w_arm_R);
		} else if (clip_id == 1) { // eerie forward float glide
			p.y += (0.06 + 0.04 * s1) * sz.y;
			p = pivot_rot_x(p, waist_piv, 0.22, w_upper);
			p.z -= 0.16 * hsz.z * w_robe; // robes trail behind
			p = pivot_rot_x(p, sh_L, 0.25 + 0.12 * s1, w_arm_L);
			p = pivot_rot_x(p, sh_R, 0.25 - 0.12 * s1, w_arm_R);
		} else if (clip_id == 2) { // void bolt cast
			p.y += 0.05 * sz.y;
			p = pivot_rot_y(p, waist_piv, -0.26 * wind_strike, w_upper);
			p = pivot_rot_x(p, sh_L, -0.92 * max(0.0, wind_strike) - 0.20, w_arm_L);
			p = pivot_rot_x(p, sh_R, -0.92 * max(0.0, wind_strike) - 0.20, w_arm_R);
			v_em_mask = max(0.0, wind_strike) * (w_arm_L + w_arm_R + 0.35 * w_upper);
		} else if (clip_id == 3) { // void ascension ritual!
			p.y += (0.05 + 0.14 * arc) * sz.y;
			p = pivot_rot_z(p, sh_L,  0.95 * arc, w_arm_L);
			p = pivot_rot_z(p, sh_R, -0.95 * arc, w_arm_R);
			p = pivot_rot_x(p, waist_piv, -0.16 * arc, w_upper);
			v_em_mask = arc * 0.95;
		} else if (clip_id == 4) {
			p = pivot_rot_x(p, waist_piv, -0.32 * arc, w_upper);
			p.z -= arc * 0.15 * hsz.z;
		} else {
			vec3 feet_piv = vec3(mid.x, bb_min.y + sz.y * 0.10, mid.z);
			p = pivot_rot_x(p, feet_piv, 1.35 * ease_out, 1.0);
			p.y -= 0.12 * sz.y * ease_out;
		}
	}

	VERTEX = p;
}

void fragment() {
	vec4 base = has_albedo ? texture(albedo_tex, UV) * albedo_col : albedo_col;
	ALBEDO = base.rgb;
	if (has_orm) {
		vec3 orm = texture(orm_tex, UV).rgb;
		AO = orm.r;
		ROUGHNESS = clamp(orm.g * roughness_val, 0.18, 0.98);
		METALLIC = clamp(orm.b * metallic_val, 0.0, 1.0);
	} else {
		ROUGHNESS = roughness_val;
		METALLIC = metallic_val;
	}
	if (has_normal) {
		NORMAL_MAP = texture(normal_tex, UV).rgb;
	}
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.8);
	EMISSION = em_color * (v_em_mask * em_boost * 0.34 + fres * (0.12 + v_em_mask * em_boost * 0.68));
}
"""

func _initialize() -> void:
	run.call_deferred()

func _collect_meshes(node: Node, out: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D:
		out.append(node as MeshInstance3D)
	for ch in node.get_children():
		_collect_meshes(ch, out)

func _compute_world_aabb(meshes: Array[MeshInstance3D]) -> AABB:
	var has_aabb := false
	var combined := AABB()
	for mi in meshes:
		if mi.mesh == null:
			continue
		var local_bb := mi.mesh.get_aabb()
		var xf := mi.global_transform
		for i in 8:
			var pt := xf * local_bb.get_endpoint(i)
			if not has_aabb:
				combined = AABB(pt, Vector3.ZERO)
				has_aabb = true
			else:
				combined = combined.expand(pt)
	return combined

func _apply_deform_shader(meshes: Array[MeshInstance3D], sh: Shader, arch: int, bb: AABB, em_col: Color) -> Array[ShaderMaterial]:
	var mats: Array[ShaderMaterial] = []
	for mi in meshes:
		if mi.mesh == null:
			continue
		var sc := mi.mesh.get_surface_count()
		for si in sc:
			var orig := mi.get_active_material(si)
			var sm := ShaderMaterial.new()
			sm.shader = sh
			sm.set_shader_parameter("archetype", arch)
			sm.set_shader_parameter("bb_min", bb.position)
			sm.set_shader_parameter("bb_max", bb.position + bb.size)
			sm.set_shader_parameter("em_color", Vector3(em_col.r, em_col.g, em_col.b))
			if orig is StandardMaterial3D:
				var std := orig as StandardMaterial3D
				sm.set_shader_parameter("albedo_col", std.albedo_color)
				if std.albedo_texture != null:
					sm.set_shader_parameter("albedo_tex", std.albedo_texture)
					sm.set_shader_parameter("has_albedo", true)
				if std.normal_texture != null:
					sm.set_shader_parameter("normal_tex", std.normal_texture)
					sm.set_shader_parameter("has_normal", true)
				if std.roughness_texture != null:
					sm.set_shader_parameter("orm_tex", std.roughness_texture)
					sm.set_shader_parameter("has_orm", true)
				sm.set_shader_parameter("metallic_val", std.metallic)
				sm.set_shader_parameter("roughness_val", std.roughness)
			mi.set_surface_override_material(si, sm)
			mats.append(sm)
	return mats

func run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	var sh := Shader.new()
	sh.code = DEFORM_SHADER_CODE

	# Build clean transparent 3D studio SubViewport
	var vp := SubViewport.new()
	vp.size = Vector2i(FRAME_SIZE, FRAME_SIZE)
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_2X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.own_world_3d = true
	root.add_child(vp)

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 0, 0, 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.86, 0.90, 0.96)
	env.ambient_light_energy = 1.05
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)

	var key_light := DirectionalLight3D.new()
	key_light.light_color = Color(1.0, 0.95, 0.88)
	key_light.light_energy = 1.85
	key_light.rotation_degrees = Vector3(-48, -32, 0)
	vp.add_child(key_light)

	var fill_light := DirectionalLight3D.new()
	fill_light.light_color = Color(0.76, 0.86, 1.0)
	fill_light.light_energy = 0.78
	fill_light.rotation_degrees = Vector3(-26, 128, 0)
	vp.add_child(fill_light)

	var rim_light := DirectionalLight3D.new()
	rim_light.light_energy = 1.20
	rim_light.rotation_degrees = Vector3(-28, 180, 0)
	vp.add_child(rim_light)

	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.near = 0.05
	cam.far = 64.0
	vp.add_child(cam)
	cam.current = true

	var filter_boss := OS.get_environment("BOSS_FILTER")
	for boss_id: String in BOSS_CONFIGS.keys():
		if not filter_boss.is_empty() and boss_id != filter_boss:
			continue
		var cfg: Dictionary = BOSS_CONFIGS[boss_id]
		var glb_path := "%s/%s.glb" % [GLB_DIR, boss_id]
		if not FileAccess.file_exists(glb_path):
			printerr("Missing GLB: ", glb_path)
			continue

		var gltf := GLTFDocument.new()
		var state := GLTFState.new()
		var err := gltf.append_from_file(glb_path, state)
		if err != OK:
			printerr("GLTF load error for ", boss_id, ": ", err)
			continue
		var scene_node := gltf.generate_scene(state)
		vp.add_child(scene_node)
		await process_frame

		var meshes: Array[MeshInstance3D] = []
		_collect_meshes(scene_node, meshes)
		var bb := _compute_world_aabb(meshes)
		var sz := bb.size
		var center := bb.position + sz * 0.5
		var radius := maxf(maxf(sz.x, sz.y), sz.z)
		var floor_center := Vector3(center.x, bb.position.y, center.z)
		var ortho_sz := maxf(Vector2(sz.x, sz.z).length(), sz.y * 0.87 + Vector2(sz.x, sz.z).length() * 0.5) * float(cfg["ortho_mul"])
		cam.size = ortho_sz
		var target := floor_center + Vector3(0.0, ortho_sz * 0.39, 0.0)
		rim_light.light_color = cfg["rim"] as Color

		var mats := _apply_deform_shader(meshes, sh, int(cfg["arch"]), bb, cfg["em"] as Color)

		var boss_out := "%s/%s" % [OUT_DIR, boss_id]
		DirAccess.make_dir_recursive_absolute(boss_out)

		var total_rendered := 0
		for ci in CLIPS.size():
			var clip: Dictionary = CLIPS[ci]
			var cname: String = str(clip["name"])
			var fcnt: int = int(clip["frames"])
			var is_loop: bool = bool(clip["loop"])
			var clip_dir := "%s/%s" % [boss_out, cname]
			DirAccess.make_dir_recursive_absolute(clip_dir)

			var em_b := 1.0 if cname == "skill" else (0.55 if cname == "attack" else 0.08)
			for sm in mats:
				sm.set_shader_parameter("clip_id", ci)
				sm.set_shader_parameter("em_boost", em_b)

			for di in DIRECTIONS.size():
				var angle := float(di) * PI / 4.0
				# Exact match with Blender render_boss_sheets.py (down = +Z front!)
				var offset := Vector3(sin(angle), 0.70, cos(angle)) * radius * 4.0
				cam.look_at_from_position(target + offset, target, Vector3.UP)

				for fi in fcnt:
					var ph := (float(fi) / float(fcnt)) if is_loop else (float(fi) / float(maxi(1, fcnt - 1)))
					for sm in mats:
						sm.set_shader_parameter("phase", ph)
					await process_frame
					await RenderingServer.frame_post_draw
					var img := vp.get_texture().get_image()
					img.save_png("%s/d%d_f%02d.png" % [clip_dir, di, fi])
					total_rendered += 1

		print("RENDERED BOSS ", boss_id, " frames=", total_rendered, " ortho=", snappedf(ortho_sz, 0.01))
		scene_node.queue_free()
		await process_frame

	print("ALL_BOSS_ANIMATIONS_RENDERED")
	quit(0)
