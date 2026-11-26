// Vento na vegetação (ESCOPO §5 Etapa 2.6): inclina a copa para os lados, com o PÉ parado.
// O sprite é desenhado com offset = -pé, então no espaço local o pé fica em (0, 0) e tudo
// que está acima dele tem y negativo. Deslocar x proporcional à altura = "cisalhamento"
// ancorado no chão: o tronco não sai do lugar e a copa balança.
// A mesma conta existe em GDScript (Vento.deslocamento_x) para o teste GUT.
// Valores vêm de scripts/config/ambiente.gd (o script Vento preenche os uniforms).
shader_type canvas_item;

uniform float inclinacao = 0.018;
uniform float velocidade = 1.4;
uniform float fase_por_px = 0.011;
uniform float rajada = 0.0;
uniform float ganho_rajada = 0.022;

void vertex() {
	// Fase pela posição do nó no mundo: cada árvore balança num tempo diferente, e a cópia
	// da "frente" (tela cheia) balança junto com a original (mesma posição).
	float fase = MODEL_MATRIX[3].x * fase_por_px;
	float k = inclinacao * sin(TIME * velocidade + fase) + ganho_rajada * rajada;
	float altura = max(-VERTEX.y, 0.0);
	VERTEX.x += altura * k;
}
