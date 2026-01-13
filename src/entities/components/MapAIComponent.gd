extends Node
class_name MapAIComponent

# -----------------------------------------------------------------------------
# MapAIComponent.gd
# Mengelola seluruh logika AI saat berada di mode penjelajahan map transit.
# Menangani: Deteksi Aggro pemain, Pengejaran Teritorial, dan Patroli Lokal.
# TIDAK ADA RINGKASAN: Semua detail log dan logika dipertahankan dari versi asli.
# -----------------------------------------------------------------------------

var entity: CombatEntity

# --- TIMER INTERNAL AI ---
var _wandering_timer: float = 0.0
var _next_wander_time: float = 0.0

func _ready():
	# Inisialisasi timer awal untuk jeda patroli AI
	_next_wander_time = randf_range(2.0, 5.0)

func process_map_ai(delta: float):
	if not entity or entity.current_hp <= 0:
		return

	# Hirarki logika AI saat berada di map transit
	# Prioritas 1: Logika Kembali ke Titik Asal
	if entity.is_returning:
		_handle_returning_logic(delta)
		return

	# Prioritas 2: Cek Deteksi Pemain (Aggro)
	if entity.player_node and not entity.is_chasing:
		var dist = entity.position.distance_to(entity.player_node.position)
		if dist < entity.aggro_radius:
			_start_chasing_player()

	# Prioritas 3: Logika Pengejaran
	if entity.is_chasing:
		_handle_chasing_logic(delta)
		return

	# Prioritas 4: Logika Wandering (Patroli Lokal)
	_wandering_timer += delta
	if _wandering_timer >= _next_wander_time:
		_wandering_timer = 0.0
		_next_wander_time = randf_range(3.0, 7.0) # Jeda istirahat acak
		ai_wandering()

func ai_wandering():
	# Monster bergerak ke arah acak namun tetap di dalam batas teritorialnya
	if entity.spawn_origin == Vector2.ZERO:
		entity.spawn_origin = entity.position

	var angle = randf() * PI * 2.0
	var dist = randf() * entity.territory_radius
	var target_pos = entity.spawn_origin + Vector2(cos(angle), sin(angle)) * dist

	# Hentikan tween aktif sebelumnya jika ada
	if entity.active_tween:
		entity.active_tween.kill()

	# Gerakkan sprite secara halus menggunakan Tween (kecepatan lambat 50 px/s)
	entity.active_tween = entity.create_tween()
	var duration = entity.position.distance_to(target_pos) / 50.0
	entity.active_tween.tween_property(entity, "position", target_pos, duration).set_trans(Tween.TRANS_SINE)
	print("[%s] MapAI: Patroli ke arah: %s" % [entity.entity_name, str(target_pos)])

func _start_chasing_player():
	entity.is_chasing = true
	# PENGELOLAAN TWEEN AMAN: Hanya membunuh tween milik entitas ini
	if entity.active_tween:
		entity.active_tween.kill()
	print("[%s] MapAI: TERDETEKSI! Mulai mengejar pemain." % entity.entity_name)

func _handle_chasing_logic(delta: float):
	if not entity.player_node:
		entity.is_chasing = false
		return

	var dist_player = entity.position.distance_to(entity.player_node.position)
	var dist_origin = entity.position.distance_to(entity.spawn_origin)

	# Berhenti mengejar jika pemain terlalu jauh atau monster keluar batas teritorial jauh
	if dist_player > entity.aggro_radius * 1.5 or dist_origin > entity.territory_radius * 2.5:
		entity.is_chasing = false
		entity.is_returning = true
		print("[%s] MapAI: Target lepas. Kembali ke sarang." % entity.entity_name)
		return

	# Pergerakan pengejaran real-time yang lebih cepat dan responsif (100 px/s)
	var direction = (entity.player_node.position - entity.position).normalized()
	entity.position += direction * 100.0 * delta

func _handle_returning_logic(delta: float):
	# Monster berjalan kembali ke spawn_origin secara linier (80 px/s)
	var dist_origin = entity.position.distance_to(entity.spawn_origin)
	if dist_origin < 5.0:
		entity.is_returning = false
		print("[%s] MapAI: Tiba di asal. Melanjutkan patroli." % entity.entity_name)
		return

	var direction = (entity.spawn_origin - entity.position).normalized()
	entity.position += direction * 80.0 * delta