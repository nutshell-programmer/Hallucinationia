shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;

// Change these parameters below to change how the shader looks.
uniform float pixel_size = 2.0;
uniform float color_steps = 5.0;


uniform float saturation = 0.4; 
uniform vec3 tint : source_color = vec3(0.78, 0.9, 0.8); 
uniform float darkness = 1.35; 
uniform float dither_strength = 0.8;

const float bayer[16] = {
	0.0, 8.0, 2.0, 10.0,
	12.0, 4.0, 14.0, 6.0,
	3.0, 11.0, 1.0, 9.0,
	15.0, 7.0, 13.0, 5.0
};

void fragment() {
	vec2 screen_size = 1.0 / SCREEN_PIXEL_SIZE;

	vec2 grid_pos = floor(SCREEN_UV * screen_size / pixel_size);
	vec2 uv = grid_pos * pixel_size / screen_size;
	vec4 col = texture(screen_texture, uv);

	float grey = dot(col.rgb, vec3(0.299, 0.587, 0.114));
	col.rgb = mix(vec3(grey), col.rgb, saturation);
	col.rgb *= tint;
	col.rgb = pow(col.rgb, vec3(darkness));

	vec2 b = mod(grid_pos, 4.0);
	float d = bayer[int(b.x) + int(b.y) * 4] / 16.0 - 0.5;
	col.rgb += d * dither_strength / color_steps;

	col.rgb = floor(col.rgb * color_steps + 0.5) / color_steps;

	COLOR = col;
}
