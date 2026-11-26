extends RefCounted
## As 6 cores de lixeira usadas no jogo (CONAMA 275/2001, ver ESCOPO §3).
## A ORDEM define as teclas 1 a 6 e o giro com Q/E.

# ESCOPO §3: as 6 cores, na ordem das teclas 1 a 6
const ORDEM: Array[String] = ["azul", "vermelho", "verde", "amarelo", "marrom", "cinza"]

# ESCOPO §3: material associado a cada cor (aparece no HUD e no texto de erro)
const MATERIAL := {
	"azul": "PAPEL",
	"vermelho": "PLÁSTICO",
	"verde": "VIDRO",
	"amarelo": "METAL",
	"marrom": "ORGÂNICO",
	"cinza": "REJEITO",
}

# ESCOPO §6: nome da cor escrito na tela
const NOME := {
	"azul": "AZUL",
	"vermelho": "VERMELHO",
	"verde": "VERDE",
	"amarelo": "AMARELO",
	"marrom": "MARROM",
	"cinza": "CINZA",
}

# ESCOPO §6: "lixeiras nas cores mais fortes da tela" (saturadas; o cenário fica em pastel)
const RGB := {
	"azul": Color(0.10, 0.38, 0.95),
	"vermelho": Color(0.92, 0.12, 0.15),
	"verde": Color(0.10, 0.70, 0.25),
	"amarelo": Color(1.00, 0.82, 0.05),
	"marrom": Color(0.50, 0.28, 0.10),
	"cinza": Color(0.45, 0.45, 0.48),
}

# ESCOPO §6: "cada cor também tem um ícone, para daltônicos".
# Provisório: sigla de 2 letras do material até a arte definitiva.
const ICONE := {
	"azul": "Pa",
	"vermelho": "Pl",
	"verde": "Vi",
	"amarelo": "Me",
	"marrom": "Or",
	"cinza": "Re",
}
