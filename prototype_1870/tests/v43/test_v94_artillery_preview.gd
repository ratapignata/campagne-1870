extends SceneTree
const Rules=preload("res://war_engine/core/engine.gd")
const Preview=preload("res://war_engine/presentation/artillery_preview.gd")
var checks=0
var failures=0
func check(ok: bool,label: String):
 checks+=1
 if not ok:failures+=1;printerr("FAIL: "+label)
func _initialize():call_deferred("run")
func run():
 root.size=Vector2i(1280,720)
 var game=load("res://main.tscn").instantiate();root.add_child(game);game.ai_enabled=false;game.music_player.stop();game.sound_enabled=false
 await process_frame
 game.new_game(0);game.ai_enabled=false
 var pack=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));pack.rules.support.enabled=false;pack.rules.fog.enabled=false;pack.map.tiles.fill("plain");pack.map.elevations.fill(0);pack.map.river_edges=[]
 var units=[]
 for id in ["art_fr_Ducrot0","fr_7","pru_36"]:
  for u in pack.units:
   if u.id==id:units.append(u.duplicate(true))
 pack.units=units
 for n in range(3):pack.units[n].arrival_turn=1
 pack.units[0].cell=[13,6];pack.units[1].cell=[9,5];pack.units[2].cell=[13,10]
 var e=Rules.new(pack);e.new_game(0,"hard");game.engine=e;game.map.engine=e;game.refresh();game.on_cell(e.unit_cell(e.state.units[0]))
 var before=e.state.duplicate(true);var original_pack=e.pack.duplicate(true);var potential=Preview.after_deployment(e,0)
 check(not potential.is_empty() and game.map.potential_fire_cells==potential and game.map.fire_cells.is_empty(),"limbered battery shows conditional golden range, without an actual firing order")
 var intersection=[]
 for at in game.map.reachable:
  if potential.has(at) and e.known_unit_at(at,0)<0:intersection.append(at)
 check(not intersection.is_empty(),"white movement dots and potential yellow range have simultaneous native cells")
 check(not game.map.fire_target_lit(2) and e.fire_status(0,2)=="limbered","hypothetical range does not illuminate a target as immediately shootable")
 for z in [0.6,1.0,1.8]:
  game.map.zoom=z;game.map.focus=game.map.world(e.unit_cell(e.state.units[0]));game.map.queue_redraw();await process_frame
  check(game.map.potential_fire_cells==potential and e.state==before and e.pack==original_pack,"zoom preserves state and both overlays "+str(z))
  var args=OS.get_cmdline_user_args()
  if not args.is_empty() and DisplayServer.get_name()!="headless":
   await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png(args[0]+"/artillery_v94_limbered_"+str(z)+".png")
 var target=e.unit_cell(e.state.units[2]);var strength=e.state.units[2].strength
 game.on_cell(target);game.on_cell(target)
 check(e.state.units[2].strength==strength and e.state.units[0].ap==16 and e.state.shots==0,"two touches cannot fire a limbered gun or spend free AP")
 game.target=-1;game.map.combat_ttl=0;game.change_deployment()
 check(e.state.units[0].deployed and e.state.units[0].ap==12 and game.map.potential_fire_cells.is_empty(),"native deployment pays one PA and removes hypothetical overlay")
 check(game.map.fire_cells==e.artillery_fire_cells(0) and game.map.fire_target_lit(2),"deployed view uses actual legal shooting cells")
 game.on_cell(target);game.on_cell(target)
 check(e.state.units[2].strength<strength and e.state.units[0].ap==0,"actual three-PA shot remains a separate paid action")
 game.map.combat_ttl=0;e.state.units[0].deployed=false;e.state.units[0].done=true;e.state.units[0].ap=0;game.target=-1;game.refresh();before=e.state.duplicate(true)
 check(not game.map.potential_fire_cells.is_empty() and game.map.fire_cells.is_empty() and e.state==before,"zero-AP limbered preview is explicitly future geometry and grants no firing budget")
 e.pack.map.tiles[e.index(Vector2i(13,8))]="forest";e.state.units[0].done=false;e.state.units[0].ap=16;game.refresh()
 check(not game.map.potential_fire_cells.has(target),"forest masks the hypothetical range exactly as native cannon LOS")
 e.pack.map.tiles[e.index(Vector2i(13,8))]="plain";e.pack.rules.fog.enabled=true;e.refresh_intel();e.vision_cache[0].levels.erase("2");before=e.state.duplicate(true);var hidden=Preview.after_deployment(e,0);var raw=e.state.units[2].strength;e.state.units[2].strength=0;var absent=Preview.after_deployment(e,0);e.state.units[2].strength=raw
 check(hidden==absent and e.state==before,"a hidden unit cannot change the hypothetical overlay or gain a report")
 game.on_cell(e.unit_cell(e.state.units[0]));check(game.map.potential_fire_cells.is_empty(),"deselection clears the conditional overlay")
 var pr_pack=pack.duplicate(true);pr_pack.units=[]
 var original=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"))
 for id in ["art_pr_Schachtmeyer0","fr_7"]:
  for u in original.units:
   if u.id==id:pr_pack.units.append(u.duplicate(true))
 pr_pack.rules.fog.enabled=false
 for n in range(2):pr_pack.units[n].arrival_turn=1
 pr_pack.units[0].cell=[13,6];pr_pack.units[1].cell=[24,18]
 var pr=Rules.new(pr_pack);pr.new_game(1,"hard");pr.state.side=1;var untouched=pr.state.duplicate(true);var pr_cells=Preview.after_deployment(pr,0)
 check(pr_cells.has(pr.index(Vector2i(21,6))) and not pr_cells.has(pr.index(Vector2i(22,6))),"Prussian hypothetical deployment keeps the real eight-hex Krupp range")
 check(pr.state==untouched and pr.state.units[0].ap==16 and not pr.state.units[0].deployed,"Prussian preview also grants no deployment or PA")
 game.playing=false;game.queue_free();await process_frame;await process_frame
 print("V94 ARTILLERY DEPLOYMENT PREVIEW ",checks-failures,"/",checks);quit(1 if failures else 0)
