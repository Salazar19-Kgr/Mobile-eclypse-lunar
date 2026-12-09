extends RefCounted
## Que activa cada nivel de calidad grafica. Baja es la de arranque en moviles.

const PERFILES := {
	"low": {"shadows": false, "msaa": 0, "glow": false, "trees": 60, "far": 140.0},
	"medium": {"shadows": true, "msaa": 1, "glow": false, "trees": 130, "far": 220.0},
	"high": {"shadows": true, "msaa": 2, "glow": true, "trees": 240, "far": 320.0},
}

static func for_quality(q: String) -> Dictionary:
	return PERFILES.get(q, PERFILES["low"])
