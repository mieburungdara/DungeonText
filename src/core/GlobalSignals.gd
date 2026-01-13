# GlobalSignals.gd
# Berfungsi sebagai bus sinyal global untuk komunikasi antar modul.
extends Node

# Sinyal saat karakter pemain tewas
signal party_member_died(character_id: String)

# Sinyal saat waktu di dunia permainan maju 1 jam
signal time_passed_one_hour(hour: int)

# Sinyal saat kondisi Game Over terpenuhi
signal game_over()
