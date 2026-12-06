shader_type spatial;
render_mode specular_schlick_ggx;

uniform sampler2D map_art_tex : source_color, filter_linear_mipmap;
uniform sampler2D surface_tex : filter_linear_mipmap;
uniform float has_surface = 0.0;
uniform float zoom_detail : hint_range(0.0, 1.0) = 0.25;
uniform float is_pyra = 0.0;
uniform float is_aether = 0.0;
uniform float is_hell = 0.0;

void fragment() {
	vec3 col = texture(map_art_tex, UV).rgb;
	// Detect ocean vs land by blue dominance & low brightness (disabled in Hell Realm spacetime void!)
	float ocean = is_hell > 0.5 ? 0.0 : (smoothstep(0.04, 0.14, col.b - max(col.r, col.g)) * (1.0 - smoothstep(0.42, 0.62, col.g)));

	// Subtle animated ocean wave shimmer
	float wave = sin(UV.x * 160.0 + TIME * 1.4) * cos(UV.y * 140.0 - TIME * 1.1) * 0.025;
	vec3 ocean_col = col + vec3(0.02, 0.06, 0.09) * wave;
	col = mix(col, ocean_col, ocean);

	// Crisp hand-painted relief shading from vertex hillshade
	vec3 shaded = col * mix(vec3(0.88, 0.92, 0.98), COLOR.rgb, 1.0 - ocean * 0.85);
	vec3 emissive = vec3(0.0);

	// Progressive zoom sharpening of REAL in-game roads, lava, and water from surface.png!
	if (has_surface > 0.5) {
		vec4 surf = texture(surface_tex, UV);
		float lava_m = surf.r;
		float road_m = surf.b;

		if (is_hell > 0.5) {
			float is_void = step(col.b, 0.09) * step(col.r, 0.06);
			float hell_lava = max(lava_m, surf.g) * (1.0 - is_void);
			if (hell_lava > 0.25) {
				emissive += vec3(1.0, 0.32, 0.06) * hell_lava * (0.95 + 0.25 * sin(TIME * 3.0));
			}
			float road_core = smoothstep(0.32, 0.58, road_m);
			shaded = mix(shaded, vec3(0.38, 0.18, 0.20), road_core * 0.58);
			emissive += vec3(0.42, 0.10, 0.18) * road_core * 0.12;
			if (is_void > 0.5) {
				float neb = 0.5 + 0.5 * sin(UV.x * 26.0 + UV.y * 22.0 + TIME * 0.7);
				shaded = mix(vec3(0.020, 0.008, 0.042), vec3(0.075, 0.018, 0.115), neb * 0.50);
			}
		} else {
			// Subtle natural stone road tint on 3D mesh (crisp vector road lines overlay cleanly on top)
			float road_vis = mix(0.28, 0.56, zoom_detail);
			float road_edge = smoothstep(0.16, 0.34, road_m) * (1.0 - smoothstep(0.40, 0.58, road_m));
			float road_core = smoothstep(0.32, 0.58, road_m);
			vec3 edge_c = is_aether > 0.5 ? vec3(0.20, 0.28, 0.40) : vec3(0.12, 0.08, 0.05);
			vec3 core_c = is_aether > 0.5
				? vec3(0.68, 0.74, 0.84)
				: (is_pyra > 0.5 ? vec3(0.56, 0.46, 0.34) : vec3(0.76, 0.68, 0.48));
			shaded = mix(shaded, edge_c, road_edge * 0.55 * road_vis);
			shaded = mix(shaded, core_c, road_core * 0.62 * road_vis);
			emissive += core_c * road_core * (0.02 + 0.06 * zoom_detail);

			if (is_pyra > 0.5 && lava_m > 0.25) {
				emissive += vec3(1.0, 0.44, 0.06) * lava_m * (0.75 + 0.25 * sin(TIME * 3.0));
			}
		}
	}

	// Subtle glowing magma veins on Pyra
	if (is_pyra > 0.5 && is_hell < 0.5) {
		float lava = smoothstep(0.66, 0.88, col.r) * smoothstep(0.18, 0.45, col.g) * (1.0 - smoothstep(0.18, 0.36, col.b));
		emissive += vec3(1.0, 0.46, 0.08) * lava * (0.95 + 0.22 * sin(TIME * 3.0));
	}
	// Subtle crystalline sheen on Aetheria snow peaks
	if (is_aether > 0.5) {
		float snow = smoothstep(0.76, 0.94, min(col.r, min(col.g, col.b)));
		emissive += vec3(0.14, 0.18, 0.24) * snow * 0.35;
	}

	// Seamless perimeter feathering into unified DEEP_OCEAN (or COSMIC_VOID in Hell Realm!)
	float edge_d = min(min(UV.x, 1.0 - UV.x), min(UV.y, 1.0 - UV.y));
	float edge_fade = smoothstep(0.0, 0.085, edge_d);
	vec3 outer_bg = is_hell > 0.5 ? vec3(0.020, 0.008, 0.042) : vec3(0.078, 0.196, 0.322);
	shaded = mix(outer_bg, shaded, edge_fade);
	emissive *= edge_fade;
	float ocean_eff = mix(1.0, ocean, edge_fade);

	ALBEDO = shaded;
	EMISSION = emissive;
	ROUGHNESS = mix(0.76, is_hell > 0.5 ? 0.88 : 0.22, ocean_eff);
	METALLIC = mix(0.0, is_hell > 0.5 ? 0.02 : 0.06, ocean_eff);
}
