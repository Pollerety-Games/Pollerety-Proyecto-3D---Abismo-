extends Node

# --- REFERENCIAS INTERNAS (se conectan dentro de ciclo_dia_noche.tscn) ---
@export_group("Referencias")
@export var ciclo: CicloDiaNoche
@export var pivote_celeste: Node3D
@export var sol: DirectionalLight3D
@export var luna: DirectionalLight3D

# --- INTENSIDAD Y COLORES DE LAS LUCES ---
@export_group("Iluminación")
# Intensidad del sol al mediodía
@export var energia_sol_dia: float = 1.15
# Intensidad suave de la luna de noche (subilo a 0.35 si querés noches más claras)
@export var energia_luna_noche: float = 0.22
# Color del sol arriba de todo (blanco cálido) y cerca del horizonte (naranja)
@export var color_sol_dia: Color = Color(1.0, 0.97, 0.90)
@export var color_sol_horizonte: Color = Color(1.0, 0.56, 0.28)
# Tinte azulado frío para la luz lunar nocturna
@export var color_luna: Color = Color(0.55, 0.68, 0.95)


# El guion bajo en "_delta" evita advertencias amarillas de Godot porque acá no usamos delta
func _process(_delta: float) -> void:
	# Protección: si faltó asignar el nodo raíz CicloDiaNoche, no hace nada
	if not ciclo:
		return

	# Gira el pivote en el eje X arrastrando al Sol y la Luna juntos
	if pivote_celeste:
		pivote_celeste.rotation_degrees.x = ciclo.angulo_x

	# Lee la altura actual del sol (-1.0 a +1.0)
	var altura := ciclo.altura_sol
	# Peso del amanecer/atardecer: vale 1.0 justo en el horizonte y 0.0 lejos del horizonte
	var peso_atardecer := clampf(1.0 - absf(altura) / 0.25, 0.0, 1.0)

	# 1. Actualiza el Sol: sube suave al salir y se tiñe de naranja cerca del horizonte
	if sol:
		var factor_sol := smoothstep(-0.05, 0.20, altura)
		sol.light_energy = lerpf(0.0, energia_sol_dia, factor_sol)
		sol.light_color = color_sol_dia.lerp(color_sol_horizonte, peso_atardecer)
		# Apaga el nodo de noche para no gastar recursos calculando sombras invisibles
		sol.visible = sol.light_energy > 0.01

	# 2. Actualiza la Luna: se prende suave recién cuando el Sol ya bajó del horizonte
	if luna:
		var factor_luna := smoothstep(0.05, 0.30, -altura)
		luna.light_energy = lerpf(0.0, energia_luna_noche, factor_luna)
		luna.light_color = color_luna
		luna.visible = luna.light_energy > 0.01
