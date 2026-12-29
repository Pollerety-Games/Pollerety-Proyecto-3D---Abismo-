extends Node

# --- REFERENCIA INTERNA ---
@export_group("Referencias")
@export var ciclo: CicloDiaNoche

# --- NIEBLA ---
@export_group("Niebla Nocturna")
# Intensidad mínima de la niebla durante la noche (más bajo = fondo del abismo más oscuro)
@export_range(0.0, 1.0, 0.05) var energia_niebla_noche: float = 0.10

# --- PALETA DEL CIELO ---
@export_group("Colores del Cielo")
@export var cielo_arriba_dia: Color = Color(0.24, 0.50, 0.86)
@export var cielo_horizonte_dia: Color = Color(0.64, 0.78, 0.92)

@export var cielo_arriba_atardecer: Color = Color(0.24, 0.22, 0.45)
@export var cielo_horizonte_atardecer: Color = Color(0.95, 0.46, 0.22)

@export var cielo_arriba_noche: Color = Color(0.02, 0.03, 0.08)
@export var cielo_horizonte_noche: Color = Color(0.05, 0.08, 0.16)

# --- TINTE PARA FONDOS SPRITE3D (Fondo_A, Fondo_B) ---
@export_group("Fondos 2D (Montañas)")
# Blanco puro de día para mantener los colores originales de la imagen
@export var tinte_fondo_dia: Color = Color(1.0, 1.0, 1.0)
# Tinte cálido para que las montañas acompañen el atardecer y el amanecer
@export var tinte_fondo_atardecer: Color = Color(0.88, 0.48, 0.36)
# Azul muy oscuro de noche (bajá estos números si las querés todavía más negras)
@export var tinte_fondo_noche: Color = Color(0.07, 0.09, 0.16)

# Referencias internas en memoria (no modifican nada guardado en disco)
var _material_cielo: ProceduralSkyMaterial = null
var _energia_niebla_original: float = 1.0
var _entorno_preparado: bool = false


# Se ejecuta en cada frame para actualizar cielo, niebla y sprites de fondo según la altura del sol
func _process(_delta: float) -> void:
	if not ciclo or not ciclo.world_environment or not ciclo.world_environment.environment:
		return

	# La primera vez prepara el material del cielo y guarda la energía original de la niebla
	if not _entorno_preparado:
		_preparar_entorno(ciclo.world_environment.environment)

	var altura := ciclo.altura_sol
	# Peso de día (0.0 de noche -> 1.0 de día) y peso del atardecer/amanecer en el horizonte
	var peso_dia := smoothstep(0.0, 0.35, altura)
	var peso_atardecer := clampf(1.0 - absf(altura) / 0.25, 0.0, 1.0)

	# 1. Mezcla los colores del cielo suavemente: Noche -> Día -> toque cálido en el horizonte
	var color_arriba := cielo_arriba_noche.lerp(cielo_arriba_dia, peso_dia).lerp(cielo_arriba_atardecer, peso_atardecer)
	var color_horizonte := cielo_horizonte_noche.lerp(cielo_horizonte_dia, peso_dia).lerp(cielo_horizonte_atardecer, peso_atardecer)

	if _material_cielo:
		_material_cielo.sky_top_color = color_arriba
		_material_cielo.sky_horizon_color = color_horizonte
		_material_cielo.ground_horizon_color = color_horizonte
		_material_cielo.ground_bottom_color = color_horizonte.darkened(0.65)

	# 2. Oscurece y tiñe la niebla del abismo sin tocar tu Height ni Density
	var env := ciclo.world_environment.environment
	var factor_niebla := smoothstep(-0.15, 0.25, altura)
	env.fog_light_energy = lerpf(energia_niebla_noche, _energia_niebla_original, factor_niebla)
	env.fog_light_color = color_horizonte

	# 3. Tiñe y oscurece por igual todos los Sprite3D de fondo (Fondo_A, Fondo_B) sin depender del ángulo
	var color_fondo := tinte_fondo_noche.lerp(tinte_fondo_dia, peso_dia).lerp(tinte_fondo_atardecer, peso_atardecer)
	for sprite in ciclo.fondos_sprite:
		if sprite:
			sprite.modulate = color_fondo


# Configura el ProceduralSkyMaterial en memoria sin tocar los valores guardados del WorldEnvironment
func _preparar_entorno(env: Environment) -> void:
	_energia_niebla_original = env.fog_light_energy

	if env.sky == null:
		env.sky = Sky.new()

	if env.sky.sky_material is ProceduralSkyMaterial:
		_material_cielo = env.sky.sky_material
	else:
		_material_cielo = ProceduralSkyMaterial.new()
		env.sky.sky_material = _material_cielo

	# Deja el disco del Sol y la Luna más chicos y nítidos en Compatibilidad
	_material_cielo.sun_angle_max = 10.0
	_material_cielo.sun_curve = 0.08
	_entorno_preparado = true
