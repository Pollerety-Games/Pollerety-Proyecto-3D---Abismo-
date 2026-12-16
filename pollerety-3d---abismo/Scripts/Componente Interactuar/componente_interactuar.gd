extends Node

# Pide el jugador para saber si está activo y para pasárselo a la torreta al interactuar
@export var jugador: Jugador

# Pide el RayCast3D de la cabeza (el "láser invisible" que sale desde tus ojos hacia adelante)
@export var raycast: RayCast3D


# Se ejecuta al apretar teclas
func _unhandled_input(event: InputEvent) -> void:
	# Si falta asignar algo o ya estás subido a la torreta, no hace nada
	if not jugador or not raycast or not jugador.control_activo:
		return

	# Comprueba dos cosas a la vez: que hayas apretado "interactuar" (E) Y que el láser esté tocando algo
	if event.is_action_pressed("interactuar") and raycast.is_colliding():
		# Obtiene exactamente el objeto 3D con el que chocó el láser (por ejemplo, la Torreta)
		var objetivo := raycast.get_collider()
		
		# Pregunta si ese objeto tiene programada una función llamada "interactuar" (así no da error si mirás una pared)
		if objetivo.has_method("interactuar"):
			# Llama a esa función y le entrega al jugador para que el objeto sepa quién interactuó
			objetivo.interactuar(jugador)
			
			# Marca la tecla E como "ya usada" en este frame para que la torreta no te baje en el mismo instante que te subiste
			get_viewport().set_input_as_handled()
