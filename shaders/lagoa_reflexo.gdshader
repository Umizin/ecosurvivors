// A lagoa reflete o céu (ESCOPO §5 Etapa 2.6). Vai na camada de tiles que têm água (inclusive
// os de beira, metade água e metade areia). Cada pixel recebe a luz do cenário; os pixels de
// ÁGUA (azul mais forte que vermelho: a água é verde-azulada e a areia é alaranjada) ganham
// ainda um brilho somado na cor do céu (laranja/rosa no pôr do sol, azul à noite).
// Por que pelo pixel e não pela célula: a beira tem areia e água no mesmo tile; tingir a
// célula inteira deixaria uma faixa de areia com a cor diferente da areia ao lado.
shader_type canvas_item;

uniform vec4 cor_cenario = vec4(1.0);
uniform vec4 cor_reflexo = vec4(1.0, 1.0, 1.0, 0.0); // a = força do reflexo
uniform float margem_agua = 0.02;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float agua = step(c.r + margem_agua, c.b);
	COLOR = vec4(c.rgb * cor_cenario.rgb + agua * cor_reflexo.rgb * cor_reflexo.a, c.a);
}
