shader_type canvas_item;

uniform vec4 color_main : source_color = vec4(0.1, 0.5, 0.9, 1.0);
uniform vec4 color_accent : source_color = vec4(0.8, 0.2, 1.0, 1.0);
uniform float intensity : hint_range(1.0, 5.0) = 2.5; // Pour le Bloom/Glow

float hash(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

void fragment() {
    // UV centré pour faire un dégradé sur la largeur du trait
    float dist_from_center = abs(UV.y - 0.5) * 2.0;
    float edge_mask = pow(1.0 - dist_from_center, 3.0);
    
    // Coordonnées d'écran pour la texture de fond
    vec2 uv = SCREEN_UV * 4.0;
    float t = TIME * 0.4;
    
    // Bruit multicouche
    float n = hash(floor(uv + t)) * 0.1; 
    n += sin(uv.x * 2.0 + t) * cos(uv.y * 2.0 - t) * 0.5;
    
    // Mélange des couleurs
    vec4 galaxy = mix(color_main, color_accent, n + 0.5);
    
    // On force la brillance au centre du trait
    vec3 final_rgb = galaxy.rgb * edge_mask * intensity;
    
    // Étoiles scintillantes
    if (hash(uv + floor(TIME * 2.0)) > 0.98) {
        final_rgb += vec3(1.5);
    }

    COLOR = vec4(final_rgb, edge_mask * COLOR.a);
}