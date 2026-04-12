shader_type canvas_item;

uniform vec4 color_bright : source_color = vec4(0.4, 0.2, 0.8, 1.0);
uniform vec4 color_dark : source_color = vec4(0.05, 0.0, 0.1, 1.0);
uniform float speed : hint_range(0.0, 5.0) = 0.5;
uniform float scale : hint_range(0.1, 10.0) = 2.0; // Contrôle la taille des nuages

float noise(vec2 uv) {
    return fract(sin(dot(uv, vec2(12.9898, 78.233))) * 43758.5453);
}

// Bruit plus doux pour éviter le clignotement sec
float smooth_noise(vec2 uv) {
    vec2 i = floor(uv);
    vec2 f = fract(uv);
    f = f * f * (3.0 - 2.0 * f);
    
    float a = noise(i);
    float b = noise(i + vec2(1.0, 0.0));
    float c = noise(i + vec2(0.0, 1.0));
    float d = noise(i + vec2(1.0, 1.0));
    
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
    // On utilise SCREEN_UV pour que la texture ne dépende pas de l'épaisseur de la ligne
    vec2 uv = SCREEN_UV * scale;
    float t = TIME * speed;
    
    // Superposition de couches de bruit pour l'effet nébuleuse
    float n = smooth_noise(uv + t * 0.1);
    n += smooth_noise(uv * 2.0 - t * 0.05) * 0.5;
    n /= 1.5;
    
    vec4 final_color = mix(color_dark, color_bright, n);
    
    // Étoiles fixes et nettes
    float stars = pow(smooth_noise(SCREEN_UV * 30.0), 20.0) * 3.0;
    final_color += vec4(stars);
    
    // On applique la couleur uniquement là où la ligne est dessinée
    // On multiplie par COLOR.a pour respecter l'opacité du Line2D
    COLOR = vec4(final_color.rgb, COLOR.a);
}