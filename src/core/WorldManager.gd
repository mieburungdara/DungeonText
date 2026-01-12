extends Node

# Mengelola state dunia.
var current_map_id: String = "loc_village_start"
var play_time_hours: int = 0
var weather: String = "Clear"
var last_direction_entered: String = "" # North, South, East, West, or ""
var active_encounter_id: String = "" # ID monster yang memicu combat saat ini


func advance_time(hours: int = 1):
    play_time_hours += hours
    print("[WorldManager] Time advanced to hour: " + str(play_time_hours))
    GlobalSignals.emit_signal("time_passed_one_hour", play_time_hours)
