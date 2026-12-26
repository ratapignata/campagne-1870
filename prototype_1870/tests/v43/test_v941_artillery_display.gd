extends SceneTree
const Rules=preload("res://war_engine/core/engine.gd")
var checks=0
var failures=0

func check(ok: bool,label: String):
	checks+=1
	if not ok:failures+=1;printerr("FAIL: "+label)

func _initialize():call_deferred("run")

func capture(game,mode: String):
	var before=game.engine.state.duplicate(true)
	for z in [0.6,1.0,1.8]:
		game.map.zoom=z;game.map.focus=(game.map.world(game.engine.unit_cell(game.engine.state.units[0]))+game.map.world(game.engine.unit_cell(game.engine.state.units[2])))*0.5
		game.map.painted_zones=0;game.map.painted_deployed_zones=0;game.map.queue_redraw()
		await process_frame;await process_frame
		if DisplayServer.get_name()!="headless":
			await RenderingServer.frame_post_draw
			check(game.map.painted_zones>0 if mode=="limbered" else game.map.painted_zones==0,"actual canvas draws yellow only while limbered: "+mode+" zoom "+str(z))
			check(game.map.painted_deployed_zones==0,"actual canvas never paints deployed artillery cells")
			var args=OS.get_cmdline_user_args()
			if not args.is_empty():root.get_texture().get_image().save_png(args[0]+"/v941_"+mode+"_"+str(z)+".png")
		check(game.engine.state==before,"rendering preserves live unit state: "+mode+" zoom "+str(z))

func run():
	root.size=Vector2i(1280,720)
	var game=load("res://main.tscn").instantiate();root.add_child(game);game.ai_enabled=false;game.music_player.stop();game.sound_enabled=false
	await process_frame
	game.new_game(0);game.ai_enabled=false
	var pack=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));pack.rules.support.enabled=false;pack.rules.fog.enabled=false
	pack.map.tiles.fill("plain");pack.map.elevations.fill(0);pack.map.river_edges=[]
	var units=[]
	for id in ["art_fr_Ducrot0","fr_7","pru_36"]:
		for u in pack.units:
			if u.id==id:units.append(u.duplicate(true))
	pack.units=units
	for n in range(3):pack.units[n].arrival_turn=1
	pack.units[0].cell=[13,6];pack.units[1].cell=[9,5];pack.units[2].cell=[13,10]
	var e=Rules.new(pack);e.new_game(0,"hard");game.engine=e
	var old_map=game.map;var map_slot=old_map.get_index()
	var spy=load(get_script().resource_path.get_base_dir()+"/artillery_display_spy.gd").new()
	spy.position=old_map.position;spy.size=old_map.size;spy.engine=e;spy.texts=game.texts
	game.remove_child(old_map);old_map.queue_free();game.add_child(spy);game.move_child(spy,map_slot);game.map=spy
	spy.cell_tapped.connect(game.on_cell);spy.fire_sound.connect(game.play_combat_sound);spy.assault_sound.connect(game.play_assault_sound)
	game.refresh();game.on_cell(e.unit_cell(e.state.units[0]));game.refresh()
	check(not game.map.potential_fire_cells.is_empty() and not game.map.reachable.is_empty(),"limbered gun retains yellow future range and white movement cells")
	check(game.map.fire_cells.is_empty() and not game.map.fire_target_lit(2),"future range does not turn an enemy into an immediately legal target")
	await capture(game,"limbered")
	game.change_deployment()
	check(e.state.units[0].deployed and e.state.units[0].ap==12,"deployment still costs one native PA")
	check(game.map.potential_fire_cells.is_empty() and not game.map.fire_cells.is_empty(),"deployed gun keeps its real legality data without future yellow overlay")
	check(game.map.fire_target_lit(2) and not game.map.fire_target_lit(1),"legal enemy remains lightened; friendly unit does not")
	await capture(game,"deployed")
	var target=e.unit_cell(e.state.units[2]);e.pack.map.tiles[e.index(Vector2i(13,8))]="forest";game.refresh()
	check(not game.map.fire_target_lit(2),"enemy masked by a forest does not receive target illumination")
	e.pack.map.tiles[e.index(Vector2i(13,8))]="plain";game.refresh()
	var before=e.state.duplicate(true);game.on_cell(target)
	check(e.state==before and game.target==2,"first touch still previews without changing the game")
	game.on_cell(target)
	check(e.state.shots==1 and e.state.units[0].ap==0 and e.state.units[2].strength<before.units[2].strength,"second touch still fires and pays the existing three PA")
	game.map.combat_ttl=0;game.target=-1;e.end_side();e.end_side();game.change_deployment()
	check(not e.state.units[0].deployed and e.state.units[0].ap==12 and not game.map.potential_fire_cells.is_empty(),"paid limbering restores the yellow preview on the next activation")
	game.playing=false;game.queue_free();await process_frame;await process_frame
	print("V94.1 ARTILLERY DISPLAY ",checks-failures,"/",checks);quit(1 if failures else 0)
