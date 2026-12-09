extends RefCounted
## Catalogo de expresiones y acciones de Lumi. Solo datos y reglas; sin dependencias del motor.

const EXPRESIONES := ["feliz", "sonriente", "emocionada", "sorprendida", "confundida", "triste", "preocupada", "dormida", "guinando"]
const ACCIONES := ["saludo", "alegria", "sorpresa", "tristeza", "preocupacion", "explicacion", "celebracion", "descanso", "despedida", "aparecer", "desaparecer"]

## Expresion por defecto de cada accion.
const EXPRESION_DE_ACCION := {
	"saludo": "feliz", "alegria": "sonriente", "sorpresa": "sorprendida", "tristeza": "triste",
	"preocupacion": "preocupada", "explicacion": "sonriente", "celebracion": "emocionada",
	"descanso": "dormida", "despedida": "guinando", "aparecer": "feliz", "desaparecer": "guinando",
}

## Receta de movimiento: [escala_pico, inclinacion_en_grados, giro_en_grados, duracion_en_segundos]
const MOVIMIENTO := {
	"saludo": [1.10, 8.0, 0.0, 0.8], "alegria": [1.15, 6.0, 0.0, 0.7], "sorpresa": [1.30, 0.0, 0.0, 0.45],
	"tristeza": [0.92, -10.0, 0.0, 1.2], "preocupacion": [0.96, -6.0, 0.0, 1.0], "explicacion": [1.05, 4.0, 0.0, 0.9],
	"celebracion": [1.25, 10.0, 360.0, 1.1], "descanso": [0.95, -4.0, 0.0, 1.6], "despedida": [1.08, 8.0, 0.0, 0.9],
	"aparecer": [1.20, 0.0, 360.0, 0.8], "desaparecer": [0.0, 0.0, 360.0, 0.7],
}

static func es_expresion(nombre: String) -> bool:
	return EXPRESIONES.has(nombre)

static func es_accion(nombre: String) -> bool:
	return ACCIONES.has(nombre)

static func expresion_de(accion: String) -> String:
	return str(EXPRESION_DE_ACCION.get(accion, "feliz"))
