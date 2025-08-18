shader_type spatial;
render_mode blend_mix, cull_back; 

// Transparency controls
uniform bool make_transparent = false;
uniform float transparency_amount : hint_range(0.0, 1.0) = 0.5;

// Object color
uniform vec4 object_color : source_color = vec4(1.0, 0.5, 0.0, 1.0); // Orange

// Emission controls
uniform vec3 emission_color : source_color = vec3(1.0, 0.0, 0.0); // Red glow
uniform float emission_strength : hint_range(0.0, 10.0) = 1.0;

void fragment() {
    // Normal lighting + GI
    ALBEDO = object_color.rgb;

    // Transparency
    ALPHA = make_transparent ? transparency_amount : 1.0;

    // Emission
    EMISSION = emission_color * emission_strength;
}
