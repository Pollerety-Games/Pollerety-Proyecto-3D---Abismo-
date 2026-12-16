extends Node

# Pide desde el Inspector a qué jugador tiene que mover
@export var jugador: Jugador


# Se ejecuta en cada paso fijo de físicas (ideal para movimiento, gravedad y colisiones)
# "delta" es el tiempo en segundos que pasó desde el frame anterior (sirve para que ande igual en cualquier PC)
func _physics_process(delta: float) -> void:
	# Si olvidaste asignar el jugador en el Inspector O si el jugador está subido a la torreta, frena acá y no hace nada
	if not jugador or not jugador.control_activo:
		return

	# Si el jugador está en el aire (no toca el piso), le suma la gravedad para que caiga
	if not jugador.is_on_floor():
		jugador.velocity += jugador.get_gravity() * delta

	# Lee tus 4 teclas del Mapa de Entrada y devuelve un vector 2D (X = izquierda/derecha, Y = adelante/atrás)
	var input_dir := Input.get_vector("mover_izquierda", "mover_derecha", "mover_adelante", "mover_atras")
	
	# Convierte ese input 2D a una dirección 3D orientada hacia donde está mirando el cuerpo del jugador
	# .normalized() evita que caminar en diagonal (W+D) sea más rápido que caminar derecho
	var direccion := (jugador.transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()

	# Si estás apretando alguna tecla de movimiento...
	if direccion:
		# Aplica la velocidad en los ejes horizontales X y Z usando la velocidad guardada en jugador.gd
		jugador.velocity.x = direccion.x * jugador.velocidad
		jugador.velocity.z = direccion.z * jugador.velocidad
	else:
		# Si soltaste las teclas, frena la velocidad hacia 0 para no patinar
		jugador.velocity.x = move_toward(jugador.velocity.x, 0.0, jugador.velocidad)
		jugador.velocity.z = move_toward(jugador.velocity.z, 0.0, jugador.velocidad)

	# Ejecuta el movimiento real del CharacterBody3D respetando choques contra pisos y paredes
	jugador.move_and_slide()
