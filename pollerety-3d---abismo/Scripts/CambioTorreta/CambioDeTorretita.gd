extends Node

# Nombre opcional en el Mapa de Entrada (si no existe, usa la tecla T directamente)
@export var accion_cambiar: StringName = &"cambiar_torreta"

var _torretas: Array[Torreta] = []
var _transforms_iniciales: Array[Transform3D] = []

func _ready() -> void:
	for hijo in get_children():
		if hijo is Torreta:
			_torretas.append(hijo)
			_transforms_iniciales.append(hijo.global_transform)

	if _torretas.size() < 2:
		push_warning("CambioDeTorretita: Se necesitan al menos 2 torretas hijas.")

func _unhandled_input(event: InputEvent) -> void:
	var indice_actual := _buscar_torreta_ocupada()
	if indice_actual == -1 or _torretas.size() < 2:
		return

	if not _se_presiono(event, accion_cambiar, KEY_T):
		return

	var siguiente_indice := (indice_actual + 1) % _torretas.size()
	_cambiar_torreta(indice_actual, siguiente_indice)
	get_viewport().set_input_as_handled()

func _buscar_torreta_ocupada() -> int:
	for i in range(_torretas.size()):
		if _torretas[i].esta_ocupada:
			return i
	return -1

func _cambiar_torreta(indice_actual: int, siguiente_indice: int) -> void:
	var actual := _torretas[indice_actual]
	var nueva := _torretas[siguiente_indice]
	var jugador: Jugador = actual._jugador_actual
	if not jugador:
		return

	# Mantiene al jugador detrás de la nueva torreta aunque miren en sentidos opuestos
	var offset_local := _transforms_iniciales[indice_actual].affine_inverse() * jugador.global_position
	var destino := _transforms_iniciales[siguiente_indice] * offset_local
	destino.y = jugador.global_position.y

	actual._salir()
	jugador.velocity = Vector3.ZERO
	jugador.global_position = destino
	nueva.interactuar(jugador)

func _se_presiono(event: InputEvent, accion: StringName, tecla_respaldo: Key) -> bool:
	if InputMap.has_action(accion):
		return event.is_action_pressed(accion)
	return event is InputEventKey and event.pressed and not event.echo and event.keycode == tecla_respaldo
