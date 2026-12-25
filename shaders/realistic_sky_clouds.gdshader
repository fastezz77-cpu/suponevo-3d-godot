shader_type sky;

uniform vec3 sun_color : source_color = vec3(1.0, 0.94, 0.84);
uniform float sun_disk_size : hint_range(0.005, 0.08) = 0.022;
uniform float sun_glow_strength : hint_range(0.0, 2.0) = 0.55;
uniform float cloud_coverage : hint_range(0.0, 1.0) = 0.42;
uniform float cloud_darkness : hint_range(0.0, 1.0) = 0.18;
uniform float cloud_speed : hint_range(0.0, 0.2) = 0.012;
uniform float fog_amount : hint_range(0.0, 1.0) = 0.08;
uniform float lightning_flash : hint_range(0.0, 1.0) = 0.0;
uniform float star_intensity : hint_range(0.0, 1.0) = 0.0;
uniform float sky_brightness : hint_range(0.1, 2.0) = 0.90;

float hash21(vec2 p) {
	p = fract(p * vec2(234.34, 435.345));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

float noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float amp = 0.5;
	mat2 rot = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8));
	for (int i = 0; i < 5; i++) {
		v += amp * noise2(p);
		p = rot * p * 2.03 + vec2(13.7, 7.3);
		amp *= 0.5;
	}
	return v;
}

void sky() {
	vec3 rd = normalize(EYEDIR);
	vec3 sun_dir = normalize(LIGHT0_DIRECTION);
	float sun_el = sun_dir.y; // -1..1

	// Smooth day / golden-hour / night weights
	float day_w = smoothstep(-0.08, 0.25, sun_el);
	float sunset_w = exp(-pow((sun_el - 0.04) * 5.5, 2.0));
	float night_w = 1.0 - smoothstep(-0.18, 0.05, sun_el);

	// Zenith & horizon palette
	vec3 day_zenith = vec3(0.18, 0.42, 0.78);
	vec3 day_horizon = vec3(0.62, 0.76, 0.90);
	vec3 set_zenith = vec3(0.20, 0.22, 0.42);
	vec3 set_horizon = vec3(0.95, 0.50, 0.26);
	vec3 night_zenith = vec3(0.012, 0.020, 0.055);
	vec3 night_horizon = vec3(0.04, 0.06, 0.13);

	vec3 zenith = mix(night_zenith, day_zenith, day_w);
	vec3 horizon = mix(night_horizon, day_horizon, day_w);
	zenith = mix(zenith, set_zenith, sunset_w * 0.75);
	horizon = mix(horizon, set_horizon, sunset_w * 0.85);

	// Desaturate sky slightly under heavy clouds/fog
	float overcast = clamp(cloud_darkness * 0.85 + fog_amount * 0.65, 0.0, 0.92);
	vec3 overcast_col = mix(vec3(0.06, 0.07, 0.10), vec3(0.46, 0.50, 0.55), day_w);
	zenith = mix(zenith, overcast_col * 0.88, overcast * 0.75);
	horizon = mix(horizon, overcast_col, overcast * 0.85);

	float h_grad = pow(1.0 - clamp(rd.y, 0.0, 1.0), 3.2);
	vec3 col = mix(zenith, horizon, h_grad);

	// Ground hemisphere
	if (rd.y < 0.0) {
		vec3 gcol = mix(vec3(0.02, 0.025, 0.035), vec3(0.18, 0.19, 0.20), day_w);
		col = mix(horizon, gcol, smoothstep(0.0, -0.25, rd.y));
	}

	// Soft non-blinding sun disk + Mie atmospheric halo
	float sun_dot = max(dot(rd, sun_dir), 0.0);
	float sun_vis = smoothstep(-0.06, 0.06, sun_el) * (1.0 - overcast * 0.82);
	float mie = pow(sun_dot, 10.0) * 0.35 + pow(sun_dot, 80.0) * 0.65;
	float disk = smoothstep(cos(sun_disk_size * 1.4), cos(sun_disk_size * 0.65), sun_dot);
	col += sun_color * (mie * sun_glow_strength + disk * 2.2) * sun_vis;

	// Night stars & subtle moon
	if (rd.y > 0.02 && (night_w > 0.05 || star_intensity > 0.05)) {
		float sw = max(night_w, star_intensity) * (1.0 - overcast * 0.9);
		vec2 star_uv = rd.xz / (rd.y + 0.35) * 140.0;
		vec2 cell = floor(star_uv);
		vec2 local = fract(star_uv) - 0.5;
		float rnd = hash21(cell);
		if (rnd > 0.985) {
			float d = length(local);
			float twinkle = 0.65 + 0.35 * sin(TIME * 2.5 + rnd * 90.0);
			float star = smoothstep(0.18, 0.02, d) * twinkle * sw * smoothstep(0.02, 0.25, rd.y);
			col += vec3(0.85, 0.92, 1.0) * star * 1.6;
		}
		// Soft moon opposite sun
		vec3 moon_dir = normalize(-sun_dir + vec3(0.15, 0.25, 0.1));
		float md = max(dot(rd, moon_dir), 0.0);
		float moon = smoothstep(0.9992, 0.99965, md) * sw * 1.3 + pow(md, 64.0) * 0.18 * sw;
		col += vec3(0.75, 0.84, 1.0) * moon;
	}

	// Multi-layered realistic drifting FBM clouds
	if (rd.y > 0.01 && cloud_coverage > 0.02) {
		vec2 uv = rd.xz / (rd.y + 0.16);
		vec2 wind = vec2(TIME * cloud_speed, TIME * cloud_speed * 0.38);

		float n1 = fbm(uv * 0.85 + wind);
		float n2 = fbm(uv * 2.15 - wind * 0.65 + vec2(4.2, 1.9));
		float shape = n1 * 0.68 + n2 * 0.32;

		float thresh = mix(0.78, 0.28, cloud_coverage);
		float density = smoothstep(thresh, thresh + 0.26, shape);

		// Directional cloud shading (lit silver/gold top & rim, darker shadowed underside)
		vec2 sun_off = normalize(sun_dir.xz + vec2(0.0001)) * 0.14;
		float n_sun = fbm((uv + sun_off) * 0.85 + wind) * 0.68 + n2 * 0.32;
		float lit = clamp((shape - n_sun) * 3.2 + 0.55, 0.0, 1.0);
		float forward_scatter = pow(sun_dot, 6.0) * 0.55 * sun_vis;

		vec3 cloud_light = mix(vec3(0.10, 0.13, 0.22), vec3(0.96, 0.97, 0.99), day_w);
		cloud_light = mix(cloud_light, vec3(1.0, 0.68, 0.44), sunset_w * 0.78);
		vec3 cloud_shadow = mix(vec3(0.04, 0.05, 0.09), vec3(0.42, 0.47, 0.56), day_w);
		cloud_shadow = mix(cloud_shadow, vec3(0.32, 0.24, 0.30), sunset_w * 0.65);

		// Darken storm/rain clouds
		cloud_light = mix(cloud_light, cloud_light * 0.48, cloud_darkness);
		cloud_shadow = mix(cloud_shadow, cloud_shadow * 0.35, cloud_darkness);

		vec3 cloud_col = mix(cloud_shadow, cloud_light, lit) + sun_color * forward_scatter * (1.0 - cloud_darkness * 0.6);
		cloud_col += vec3(0.75, 0.85, 1.0) * lightning_flash * 1.8;

		// Fade clouds gently toward horizon for depth
		float horizon_fade = smoothstep(0.01, 0.22, rd.y);
		col = mix(col, cloud_col, density * horizon_fade * 0.92);
	}

	// Atmospheric horizon fog blend
	col = mix(col, horizon, clamp(fog_amount * pow(1.0 - abs(rd.y), 2.0), 0.0, 0.85));
	col += vec3(0.65, 0.78, 1.0) * lightning_flash * 0.55;

	COLOR = col * sky_brightness;
}
