// Vento no tecido (ESCOPO §5 Etapa 2.6): só a bandeira do poste ou a malha da rede de vôlei
// ondulam; o resto do sprite (poste, mastros) fica parado. Desloca a AMOSTRA da textura em
// pixels INTEIROS dentro de uma região, para continuar pixel art.
// modo 0 = bandeira: presa em cima, desloca em x e cresce para baixo (a ponta solta balança).
// modo 1 = rede: presa nos dois postes, desloca em y com envelope de seno (meio mexe mais).
shader_type canvas_item;

uniform vec4 regiao = vec4(0.0, 0.0, 0.0, 0.0); // x0, y0, x1, y1 em px da textura
uniform int modo = 0;
uniform float amplitude_px = 1.4;
uniform float velocidade = 3.2;
uniform float ondas = 0.35;
uniform float fase_por_px = 0.011;
uniform float rajada = 0.0;
uniform float ganho_rajada = 0.8;

varying float fase;
varying vec4 cor_vertice;

void vertex() {
	fase = MODEL_MATRIX[3].x * fase_por_px;
	cor_vertice = COLOR; // já vem com o modulate (a luz do dia/noite)
}

void fragment() {
	vec2 tam = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 px = floor(UV * tam);
	if (px.x >= regiao.x && px.x < regiao.z && px.y >= regiao.y && px.y < regiao.w) {
		float amp = amplitude_px * (1.0 + ganho_rajada * rajada);
		if (modo == 0) {
			float t = (px.y - regiao.y) / max(regiao.w - regiao.y, 1.0);
			px.x -= round(amp * t * sin(TIME * velocidade + fase + px.y * ondas));
		} else {
			float t = (px.x - regiao.x) / max(regiao.z - regiao.x, 1.0);
			px.y -= round(amp * sin(PI * t) * sin(TIME * velocidade + fase + px.x * ondas));
		}
		COLOR = texture(TEXTURE, (px + 0.5) / tam) * cor_vertice;
	}
}
