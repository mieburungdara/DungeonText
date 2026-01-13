extends Node

# Mengelola seluruh party pemain.
var character_ids: Array = []
# TODO: Tambahkan fungsi untuk mengelola inventory dan persiapan.

func remove_character(char_id: String):
	if char_id in character_ids:
		character_ids.erase(char_id)
		print("[PartyManager] Character " + char_id + " has died.")
		# Menggunakan fungsi bawaan Node secara benar sebagai instance
		if GlobalSignals:
			GlobalSignals.emit_signal("party_member_died", char_id)
		
		if character_ids.is_empty():
			if GlobalSignals:
				GlobalSignals.emit_signal("game_over")