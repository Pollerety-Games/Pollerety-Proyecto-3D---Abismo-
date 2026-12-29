extends Node3D

# Registra la clase "CicloDiaNoche" para que los componentes puedan pedirla por @export
class_name CicloDiaNoche

# Señal modular: avisa a otros sistemas cuando amanece (true) o anochece (false)
# Ejemplo futuro: encender luces en las torretas o cambiar el ambiente de noche
signal fase_cambiada(es_de_dia: bool)

# --- REFERENCIAS QUE SE CONECTAN EN EL MAPA ---
@export_group("Referencias del Mapa")
# Acá vas a arrastrar el WorldEnvironment de tu amigo cuando metas esta escena en el mapa
@export var world_environment: WorldEnvironment
# Opcional: si querés ver la hora actual en pantalla mientras probás, arrastrá un Label acá
@export var label_reloj: Label
# Lista de sprites de fondo (Fondo_A, Fondo_B, etc.) para oscurecerlos parejo según la hora
@export var fondos_sprite: Array[Sprite3D] = []


# --- CONFIGURACIÓN DEL TIEMPO ---
@export_group("Tiempo")
# Cuántos segundos reales dura un día completo de 24h (30.0 para probar rápido; 300.0 o 600.0 para jugar)
@export var duracion_dia_segundos: float = 30.0
# Hora en la que arranca el mapa (0.0 = medianoche, 6.0 = amanecer, 12.0 = mediodía, 18.0 = atardecer)
@export_range(0.0, 24.0, 0.1) var hora_inicial: float = 8.0
# Destildalo si alguna vez querés congelar el tiempo en la hora actual
@export var ciclo_activo: bool = true

# Variables compartidas que leen los componentes hijos en cada frame
var tiempo_del_dia: float = 0.0   # Va de 0.0 (00:00) a 1.0 (24:00)
var angulo_x: float = 0.0         # Rotación en grados que aplicará ComponenteRotarAstros
var altura_sol: float = 0.0       # -1.0 medianoche | 0.0 horizontes | +1.0 mediodía

# Recuerda si en el frame anterior era de día para emitir la señal solo una vez al cambiar
var _es_de_dia_anterior: bool = true


# Se ejecuta una sola vez al arrancar la escena
func _ready() -> void:
	# Convierte la hora inicial (0..24) al rango normalizado (0.0..1.0)
	tiempo_del_dia = fmod(hora_inicial / 24.0, 1.0)
	_recalcular_datos_solares()
	_es_de_dia_anterior = es_de_dia()


# Se ejecuta en cada frame para hacer avanzar el reloj
func _process(delta: float) -> void:
	if not ciclo_activo or duracion_dia_segundos <= 0.0:
		return

	# Avanza el tiempo normalizado y reinicia a 0.0 al completar las 24 horas
	tiempo_del_dia += delta / duracion_dia_segundos
	if tiempo_del_dia >= 1.0:
		tiempo_del_dia -= 1.0

	# Actualiza ángulo y altura solar para que los componentes los lean
	_recalcular_datos_solares()

	# Si cambió entre día y noche, emite la señal para avisar al resto del juego
	var ahora_es_dia := es_de_dia()
	if ahora_es_dia != _es_de_dia_anterior:
		_es_de_dia_anterior = ahora_es_dia
		fase_cambiada.emit(ahora_es_dia)

	# Si conectaste un Label de prueba, muestra la hora en pantalla
	if label_reloj:
		label_reloj.text = obtener_hora_reloj()


# Convierte el tiempo del día en ángulo de rotación y altura del sol
func _recalcular_datos_solares() -> void:
	# 90° = medianoche (sol abajo), 0° = amanecer, -90° = mediodía (sol arriba), -180° = atardecer
	angulo_x = 90.0 - (tiempo_del_dia * 360.0)
	# Seno invertido: devuelve +1.0 al mediodía, 0.0 a las 6:00/18:00 y -1.0 a medianoche
	altura_sol = -sin(deg_to_rad(angulo_x))


# Devuelve true entre las 6:00 y las 18:00
func es_de_dia() -> bool:
	var hora := tiempo_del_dia * 24.0
	return hora >= 6.0 and hora < 18.0


# Devuelve la hora actual como texto en formato 24h (ej: "08:15", "22:40")
func obtener_hora_reloj() -> String:
	var minutos_totales := int(tiempo_del_dia * 24.0 * 60.0)
	var horas := int(minutos_totales / 60.0) % 24
	var minutos := minutos_totales % 60
	return "%02d:%02d" % [horas, minutos]
