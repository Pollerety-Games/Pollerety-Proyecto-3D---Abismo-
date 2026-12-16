extends StaticBody3D

# Registra este script con el nombre "Torreta" para que sus componentes puedan pedir "@export var torreta: Torreta"
class_name Torreta

# Pide en el Inspector la Camera3D que pusiste atrás de la minigun
@export var camara_torreta: Camera3D

# Interruptor que avisa a los demás componentes si hay alguien usando la torreta ahora mismo
var esta_ocupada: bool = false

# Guarda temporalmente al jugador que se subió, para saber a quién devolverle el control al salir
var _jugador_actual: Jugador = null


# Función pública que llama el ComponenteInteractuar del jugador cuando la mirás de cerca y apretás E
func interactuar(jugador: Jugador) -> void:
	# Si ya está ocupada, corta acá y no hace nada
	if esta_ocupada:
		return
	
	# Guarda qué jugador se subió y prende el interruptor de la torreta
	_jugador_actual = jugador
	esta_ocupada = true
	
	# Llama a la función de jugador.gd para apagarle el movimiento WASD y la cámara en primera persona
	_jugador_actual.set_control_activo(false)
	
	# Si asignaste CameraTorreta en el Inspector, la activa para ver desde atrás del cañón
	if camara_torreta:
		camara_torreta.current = true


# Escucha las teclas mientras estás subido para detectar cuándo querés bajarte
func _unhandled_input(event: InputEvent) -> void:
	# Si la torreta está siendo usada Y apretaste la tecla "interactuar" (E)...
	if esta_ocupada and event.is_action_pressed("interactuar"):
		# Ejecuta la salida
		_salir()
		
		# Marca la tecla E como "ya usada" en este frame para que el jugador no vuelva a subirse en el mismo instante
		get_viewport().set_input_as_handled()


# Función interna que apaga la torreta y le devuelve el control al jugador
func _salir() -> void:
	# Apaga el interruptor para que ComponenteRotarTorreta deje de responder al mouse
	esta_ocupada = false
	
	# Si había un jugador guardado, le devuelve el movimiento WASD y su cámara FPS
	if _jugador_actual:
		_jugador_actual.set_control_activo(true)
		# Limpia la variable hasta la próxima vez que alguien se suba
		_jugador_actual = null
