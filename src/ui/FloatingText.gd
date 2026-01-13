extends Node2D

# -----------------------------------------------------------------------------
# FloatingText.gd
# Mengelola teks melayang untuk damage, heal, atau nama skill.
# -----------------------------------------------------------------------------

@onready var label: Label = $Label

func _ready():
	# Animasi melayang dan memudar (fade out) menggunakan Tween
	var tween = create_tween()
	tween.set_parallel(true)
	
	# Melayang ke atas sejauh 40 piksel
	tween.tween_property(self, "position:y", position.y - 40, 1.0).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	
	# Memudar (fade out)
	tween.tween_property(self, "modulate:a", 0.0, 1.0).set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN)
	
	# Hapus node setelah animasi selesai
	tween.chain().tween_callback(queue_free)

func setup(text: String, color: Color):
	# Fungsi inisialisasi yang dipanggil saat instansiasi
	# Catatan: Node belum masuk tree saat ini, jadi akses $Label mungkin gagal jika tidak hati-hati
	# Kita gunakan akses langsung jika sudah ready, atau simpan ke variabel sementara
	call_deferred("_apply_setup", text, color)

func _apply_setup(text: String, color: Color):
	if label:
		label.text = text
		label.add_theme_color_override("font_color", color)
