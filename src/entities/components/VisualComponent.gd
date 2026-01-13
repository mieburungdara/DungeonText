extends Node
class_name VisualComponent

# -----------------------------------------------------------------------------
# VisualComponent.gd
# Mengelola seluruh visualisasi entitas secara utuh.
# TIDAK ADA RINGKASAN: Detail log debug dan transisi Tween 100% identik.
# -----------------------------------------------------------------------------

var entity: CombatEntity

@onready var visual_sprite: Sprite2D
@onready var health_bar_fill: ColorRect
@onready var impact_particles: GPUParticles2D

func setup_visual_nodes(sprite: Sprite2D, bar: ColorRect, particles: GPUParticles2D):
	visual_sprite = sprite
	health_bar_fill = bar
	impact_particles = particles

func _setup_visuals(custom_icon: String = ""):
	if not visual_sprite: return
	visual_sprite.visible = true
	var tex: Texture2D
	
	# Fallback kompatibilitas parameter custom_icon
	if custom_icon != "" and Engine.has_singleton("AssetManager"):
		print("[%s] Visual: Requesting custom icon: %s" % [entity.entity_name, custom_icon])
		tex = AssetManager.get_sprite_texture(custom_icon)
	
	# Jika tidak ada custom, ambil dari Resource
	if not tex:
		if entity.character_class and entity.character_class.icon: 
			tex = entity.character_class.icon
		elif entity.monster_data and entity.monster_data.icon: 
			tex = entity.monster_data.icon
	
	# Fallback ke AssetManager berdasarkan role
	if not tex and Engine.has_singleton("AssetManager"):
		var icon_id = "icon_" + entity.primary_role.to_lower().strip_edges()
		print("[%s] Visual: Requesting icon: %s" % [entity.entity_name, icon_id])
		tex = AssetManager.get_sprite_texture(icon_id)
		
	# Fallback Terakhir: Paksa Placeholder
	if not tex and Engine.has_singleton("AssetManager"):
		tex = AssetManager.get_placeholder()
		
	if tex: 
		visual_sprite.texture = tex

func update_hp_bar(hp: float, m_hp: float):
	if health_bar_fill:
		var ratio = hp / m_hp
		health_bar_fill.size.x = ratio * 32.0
		health_bar_fill.color = Color.RED if ratio < 0.3 else Color.GREEN

func spawn_floating_text(txt: String, color: Color):
	var ft = entity.FloatingTextScene.instantiate()
	ft.position = Vector2(0, -20)
	entity.add_child(ft)
	ft.setup(txt, color)

func play_impact_effect():
	if impact_particles:
		impact_particles.restart()
		impact_particles.emitting = true

func visualize_step_movement(to: Vector2i):
	if entity.active_tween: entity.active_tween.kill()
	entity.active_tween = entity.create_tween()
	entity.active_tween.tween_property(entity, "position", Vector2(to * 32), 0.2)

func visualize_jump_movement(from: Vector2i, to: Vector2i):
	if entity.active_tween: entity.active_tween.kill()
	var target = Vector2(to * 32)
	var peak = (Vector2(from * 32) + target) / 2.0
	peak.y -= 15.0
	entity.active_tween = entity.create_tween()
	entity.active_tween.tween_property(entity, "position", peak, 0.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	entity.active_tween.parallel().tween_property(entity, "position", target, 0.1).set_delay(0.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)