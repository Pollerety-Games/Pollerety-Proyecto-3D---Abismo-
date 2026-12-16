extends CharacterBody3D

# Registra este script con el nombre "Jugador" para que los componentes puedan pedir "@export var jugador: Jugador"
class_name Jugador

# Velocidad a la que camina el personaje (con @export podés cambiarla desde el Inspector sin tocar código)
@export var velocidad: float = 5.0

# Referencia a la Camera3D en primera persona del jugador (se asigna desde el Inspector)
@export var camara: Camera3D

# Interruptor que dice si el jugador puede moverse/mirar (se pone en false cuando te subís a la torreta)
var control_activo: bool = true


# Se ejecuta una sola vez apenas aparece el jugador en el juego
func _ready() -> void:
	# Esconde la flechita del mouse y la traba en el centro de la pantalla (modo FPS)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	# Si asignaste la cámara en el Inspector, la activa como la cámara principal
	if camara:
		camara.current = true


# Escucha teclas o clics que no hayan sido usados por un menú/interfaz
func _unhandled_input(event: InputEvent) -> void:
	# Si apretás Escape ("ui_cancel"), libera el mouse para que puedas cerrar o hacer clic afuera
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


# Función pública que va a llamar la torreta para apagar (false) o devolver (true) el control al jugador
func set_control_activo(activo: bool) -> void:
	# Actualiza el interruptor con el valor que le pasen (true o false)
	control_activo = activo
	
	# Si le devolvemos el control al jugador y tiene cámara asignada, vuelve a mirar por sus ojos
	if activo and camara:
		camara.current = true
