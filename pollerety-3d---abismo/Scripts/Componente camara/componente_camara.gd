extends Node

# Pide el cuerpo del jugador (para rotarlo a izquierda y derecha)
@export var jugador: Jugador

# Pide el nodo Cabeza (para inclinarlo arriba y abajo sin inclinar el cuerpo entero)
@export var cabeza: Node3D

# Qué tan rápido gira la cámara al mover el mouse (más alto = gira más rápido)
@export var sensibilidad: float = 0.003


# Se ejecuta cada vez que hay una entrada del usuario (teclado o mouse)
func _unhandled_input(event: InputEvent) -> void:
	# Si falta asignar algo en el Inspector o estás usando la torreta, no gira la cámara del jugador
	if not jugador or not cabeza or not jugador.control_activo:
		return

	# Comprueba si el evento que llegó es específicamente un movimiento del mouse
	if event is InputEventMouseMotion:
		# Gira todo el cuerpo del jugador sobre el eje Y (izquierda/derecha)
		# El signo "-" hace que mover el mouse a la derecha gire hacia la derecha y no invertido
		jugador.rotate_y(-event.relative.x * sensibilidad)
		
		# Inclina solamente la cabeza sobre el eje X (mirar arriba/abajo)
		cabeza.rotate_x(-event.relative.y * sensibilidad)
		
		# Traba la inclinación vertical entre -80° y +80° para que no des una vuelta carnero con el cuello
		# deg_to_rad() convierte grados normales a radianes, que es la unidad interna de rotation.x
		cabeza.rotation.x = clamp(cabeza.rotation.x, deg_to_rad(-80.0), deg_to_rad(80.0))
