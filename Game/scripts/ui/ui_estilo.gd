extends RefCounted
## Estilo comun de la interfaz: paneles azul noche con borde dorado y botones redondeados.

const FONDO := Color(0.04, 0.07, 0.2, 0.8)
const ORO := Color(0.96, 0.8, 0.45)
const AZUL := Color(0.25, 0.55, 1.0)

static func caja(bg: Color = FONDO, borde: Color = ORO, radio: int = 14, ancho: int = 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = borde
	s.set_border_width_all(ancho)
	s.set_corner_radius_all(radio)
	s.content_margin_left = 10.0
	s.content_margin_right = 10.0
	s.content_margin_top = 6.0
	s.content_margin_bottom = 6.0
	s.shadow_color = Color(0, 0, 0, 0.35)
	s.shadow_size = 4
	return s

## Da a un boton el aspecto del juego. Radio grande = boton redondo.
static func boton(b: Button, bg: Color = FONDO, borde: Color = ORO, radio: int = 14) -> void:
	b.add_theme_stylebox_override("normal", caja(bg, borde, radio))
	b.add_theme_stylebox_override("hover", caja(bg.lightened(0.15), borde, radio))
	b.add_theme_stylebox_override("pressed", caja(bg.lightened(0.35), Color.WHITE, radio, 3))
	b.add_theme_stylebox_override("disabled", caja(bg.darkened(0.4), borde.darkened(0.55), radio))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_color_override("font_color", Color(1, 0.97, 0.88))
	b.add_theme_color_override("font_disabled_color", Color(0.65, 0.68, 0.78))
	b.focus_mode = Control.FOCUS_NONE

static func redondo(b: Button, color: Color, diametro: float) -> void:
	b.custom_minimum_size = Vector2(diametro, diametro)
	boton(b, color, ORO, int(diametro * 0.5))
