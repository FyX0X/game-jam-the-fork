shader_type canvas_item;

uniform vec4 color_bright : source_color = vec4(0.4, 0.2, 0.8, 1.0);
uniform vec4 color_dark : source_color = vec4(0.05, 0.0, 0.1, 1.0);
uniform float speed : hint_range(0.0, 10.0) = 1.0;

// Fonction de bruit simple pour l'effet de nuage
float noise(vec2 uv) {
    return fract(sin(dot(uv, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
    vec2 uv = UV;
    float t = TIME * speed;
    
    // Création d'un mouvement de "vague" pour la texture
    float motion = sin(uv.x * 10.0 + t) * 0.1 + cos(uv.y * 10.0 + t) * 0.1;
    
    // Mixage des couleurs galactiques
    float strength = noise(uv + motion);
    vec4 final_color = mix(color_dark, color_bright, strength);
    
    // Ajout de petits points brillants (étoiles)
    float stars = pow(noise(uv * 50.0), 20.0) * 2.0;
    final_color += vec4(stars);
    
    // On garde l'alpha de la ligne originale (pour l'antialiasing)
    COLOR = vec4(final_color.rgb, texture(TEXTURE, UV).a);
}