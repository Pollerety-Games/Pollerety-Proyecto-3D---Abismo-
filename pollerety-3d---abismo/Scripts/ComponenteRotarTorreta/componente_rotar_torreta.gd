extends Node

@export var torreta: Torreta
@export var soporte_base: Node3D
@export var eje_horizontal: Node3D
@export var eje_vertical: Node3D
@export var minigun: MeshInstance3D

@export var sensibilidad: float = 0.0025
@export var limite_abajo: float = -40.0
@export var limite_arriba: float = 40.0
@export var invertir_vertical: bool = false

var _yaw: float = 0.0
var _pitch: float = 0.0
var _estaba_ocupada: bool = false

func _ready() -> void:
	# Busca los nodos solos por nombre si quedaron vacíos en el Inspector
	if not torreta:
		torreta = _buscar_torreta_padre()
	if torreta:
		if not soporte_base:
			soporte_base = torreta.find_child("SoporteBase", true, false) as Node3D
		if not eje_horizontal:
			eje_horizontal = torreta.find_child("EjeHorizontal", true, false) as Node3D
		if not eje_vertical:
			eje_vertical = torreta.find_child("EjeVertical", true, false) as Node3D
		if not minigun:
			minigun = torreta.find_child("Minigun", true, false) as MeshInstance3D

	_centrar_ejes_en_minigun()

	if soporte_base:
		soporte_base.visible = true

func _buscar_torreta_padre() -> Torreta:
	var actual := get_parent()
	while actual:
		if actual is Torreta:
			return actual
		actual = actual.get_parent()
	return null

func _centrar_ejes_en_minigun() -> void:
	if not eje_horizontal or not eje_vertical or not minigun:
		push_warning("ComponenteRotarTorreta: No se encontró EjeHorizontal, EjeVertical o Minigun.")
		return

	# Calcula el centro visual exacto del MeshInstance3D de la minigun en el mundo
	var centro_canon: Vector3 = minigun.to_global(minigun.get_aabb().get_center())

	# Guarda la ubicación exacta de SoporteMinigun y CameraTorreta antes de subir los ejes
	var hijos_vertical: Array[Node3D] = []
	var transforms_vertical: Array[Transform3D] = []
	for hijo in eje_vertical.get_children():
		if hijo is Node3D:
			hijos_vertical.append(hijo)
			transforms_vertical.append(hijo.global_transform)

	# Coloca ambos ejes exactamente en el centro del cañón
	eje_horizontal.global_position = centro_canon
	eje_horizontal.rotation = Vector3.ZERO
	eje_vertical.position = Vector3.ZERO
	eje_vertical.rotation = Vector3.ZERO

	# Devuelve el cañón y la cámara a su lugar original sin desplazarlos
	for i in range(hijos_vertical.size()):
		hijos_vertical[i].global_transform = transforms_vertical[i]

func _process(_delta: float) -> void:
	if not torreta:
		return

	if torreta.esta_ocupada != _estaba_ocupada:
		_estaba_ocupada = torreta.esta_ocupada

		if soporte_base:
			soporte_base.visible = not _estaba_ocupada

		if not _estaba_ocupada:
			_yaw = 0.0
			_pitch = 0.0
			_aplicar_rotacion()

func _unhandled_input(event: InputEvent) -> void:
	if not torreta or not torreta.esta_ocupada:
		return

	if event is InputEventMouseMotion:
		var signo_v := 1.0 if invertir_vertical else -1.0

		_yaw -= event.relative.x * sensibilidad
		_pitch = clampf(
			_pitch + event.relative.y * sensibilidad * signo_v,
			deg_to_rad(limite_abajo),
			deg_to_rad(limite_arriba)
		)

		_aplicar_rotacion()

func _aplicar_rotacion() -> void:
	if eje_horizontal:
		eje_horizontal.rotation = Vector3(0.0, _yaw, 0.0)
	if eje_vertical:
		eje_vertical.rotation = Vector3(_pitch, 0.0, 0.0)
