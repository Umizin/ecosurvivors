extends SceneTree
var q := 0
var f := 0.6
func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("f="): f = float(a.substr(2))
	change_scene_to_file.call_deferred("res://cenas/jogo.tscn")
func _process(_d: float) -> bool:
	q += 1
	var c := current_scene
	if q == 5:
		c.get_node("Jogador").global_position = Vector2(1900, 520)
		c.get_node("Jogador").reset_physics_interpolation()
	if q == 15:
		c.get_node("Sistemas/Partida").em_andamento = false
		c.get_node("Sistemas/CicloDia").aplicar(f)
	if q == 70:
		root.get_texture().get_image().save_png("C:/Users/Paulo/AppData/Local/Temp/claude/f713a31e5c4cd272/406d74c6-4a87-4a31-90bd-238422ca16aa/scratchpad/topo_%s.png" % f)
		return true
	return false
