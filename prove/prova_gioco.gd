extends SceneTree
## Prova automatica. Dalla cartella del progetto:
## godot --headless --fixed-fps 60 --script res://prove/prova_gioco.gd
## Con "-- foto=CARTELLA" (e senza --headless) salva anche qualche schermata.

var _errori := 0
var _foto := ""
var gioco: Node2D
var riccio: CharacterBody2D


func _initialize() -> void:
	for argomento in OS.get_cmdline_user_args():
		if argomento.begins_with("foto="):
			_foto = argomento.trim_prefix("foto=")
	_prova()


func _prova() -> void:
	await _nuovo()
	await _aspetta(0.5)
	_verifica("sta a terra", riccio.is_on_floor() and absf(riccio.position.y - 144.0) < 0.5)
	await _scatta("inizio")
	var piedi := riccio.position.y
	Input.action_press("salta")
	var salita := 0.0
	for i in 40:
		await physics_frame
		salita = maxf(salita, piedi - riccio.position.y)
	Input.action_release("salta")
	_verifica("salta piu' di 3 mattonelle", salita > 48.0 and salita < 64.0)

	riccio.position = Vector2(14 * 16 + 8, 144)
	await _aspetta(0.1)
	Input.action_press("salta")
	await _aspetta(0.5)
	Input.action_release("salta")
	_verifica("il blocco da' una ghianda", gioco.ghiande == 1)
	await _aspetta(0.5)
	Input.action_press("salta")
	await _aspetta(0.5)
	Input.action_release("salta")
	_verifica("il blocco da' una ghianda sola", gioco.ghiande == 1)

	var lumaca := _lumaca_vicina()
	var quante := _lumache().size()
	riccio.position = lumaca.position + Vector2(0, -40)
	riccio.velocity = Vector2.ZERO
	await _aspetta(1.0)
	_verifica("schiaccia la lumaca dall'alto", _lumache().size() == quante - 1 and riccio.cuori == 3)
	lumaca = _lumaca_vicina()
	riccio.position = lumaca.position
	riccio.velocity = Vector2.ZERO
	await _aspetta(0.2)
	_verifica("di lato si fa male, una volta sola", riccio.cuori == 2)

	riccio.position = Vector2(82 * 16, 250)
	await _aspetta(0.2)
	_verifica("dopo una caduta torna al punto giusto", riccio.cuori == 1 and absf(riccio.position.x - (52 * 16 + 8)) < 1.0)
	riccio.position = Vector2(82 * 16, 250)
	await _aspetta(0.2)
	_verifica("finiti i cuori il gioco si ferma", gioco.finito and riccio.fermo)

	await _nuovo()
	await _gioca_da_solo()
	_verifica("il livello si puo' finire", gioco.finito and riccio.cuori > 0)
	print("        ghiande %d/%d, cuori %d" % [gioco.ghiande, gioco.ghiande_totali, riccio.cuori])
	await _aspetta(0.3)
	await _scatta("arrivo")
	print("Tutto bene" if _errori == 0 else "Errori: %d" % _errori)
	quit(_errori)


## Corre a destra e salta davanti a muri, buchi e lumache.
func _gioca_da_solo() -> void:
	var mappa: TileMapLayer = gioco.get_node("Mappa")
	var scatti := {25: "blocchi", 58: "lumache", 97: "piattaforme"}
	Input.action_press("destra")
	for i in 60 * 60:
		await physics_frame
		if gioco.finito:
			break
		var cella := mappa.local_to_map(riccio.position + Vector2(0, -8))
		if scatti.has(cella.x):
			await _scatta(scatti[cella.x])
			scatti.erase(cella.x)
		if not riccio.is_on_floor():
			if riccio.velocity.y > 0.0:
				Input.action_release("salta")
			continue
		var davanti := mappa.local_to_map(riccio.position + Vector2(14, -8))
		var muro := mappa.get_cell_source_id(davanti) != -1
		var sotto := mappa.local_to_map(riccio.position + Vector2(8, 8))
		var buco := true
		for y in range(sotto.y, 12):
			buco = buco and mappa.get_cell_source_id(Vector2i(sotto.x, y)) == -1
		var lumaca := false
		for l in _lumache():
			var distanza: Vector2 = l.position - riccio.position
			lumaca = lumaca or (distanza.x > 0.0 and distanza.x < 34.0 and absf(distanza.y) < 20.0)
		if muro or buco or lumaca:
			Input.action_release("salta")
			await physics_frame
			Input.action_press("salta")
	Input.action_release("destra")
	Input.action_release("salta")


func _nuovo() -> void:
	if gioco:
		gioco.queue_free()
		await process_frame
	gioco = load("res://scene/gioco.tscn").instantiate()
	root.add_child(gioco)
	riccio = gioco.get_node("Riccio")


func _lumache() -> Array:
	return gioco.get_node("Cose").get_children().filter(func(n: Node) -> bool: return n.has_signal("schiacciata"))


func _lumaca_vicina() -> Node2D:
	return _lumache()[0]


func _scatta(nome: String) -> void:
	if _foto == "":
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(_foto.path_join(nome + ".png"))


func _aspetta(secondi: float) -> void:
	for i in int(secondi * 60.0):
		await physics_frame


func _verifica(cosa: String, vero: bool) -> void:
	print(("ok      " if vero else "ERRORE  ") + cosa)
	if not vero:
		_errori += 1
