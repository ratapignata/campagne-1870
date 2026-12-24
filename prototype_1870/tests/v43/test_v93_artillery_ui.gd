extends SceneTree
const Rules=preload("res://war_engine/core/engine.gd")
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
 var data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));data.rules.support.enabled=false;data.rules.fog.enabled=false
 data.map.tiles.fill("plain");data.map.elevations.fill(0);data.map.river_edges=[]
 var ids=["art_fr_Ducrot0","fr_7","pru_36"];var units=[]
 for id in ids:
  for u in data.units:
   if u.id==id:units.append(u.duplicate(true))
 data.units=units
 for n in range(3):data.units[n].arrival_turn=1
 data.units[0].cell=[13,6];data.units[1].cell=[9,5];data.units[2].cell=[13,10]
 game.engine=Rules.new(data);game.engine.new_game(0,"hard");game.map.engine=game.engine
 var e=game.engine;e.state.units[0].deployed=true;game.refresh();game.on_cell(e.unit_cell(e.state.units[0]))
 var before=e.state.duplicate(true);var legal=e.artillery_fire_cells(0)
 check(game.map.fire_cells==legal and not legal.is_empty(),"overlay still uses exactly native legal fire cells")
 check(game.map.fire_target_lit(2),"valid observed enemy is illuminated")
 for z in [0.6,1.0,1.8]:
  game.map.zoom=z;game.map.focus=game.map.world(e.unit_cell(e.state.units[0]));game.map.queue_redraw();await process_frame
  var style=game.map.artillery_zone_style()
  check(style.edge.a==1.0 and style.halo.a>0.9 and style.width>=1.6,"opaque dual-tone boundary stays readable at zoom "+str(z))
  check(game.map.fire_cells==legal and e.state==before,"zoom and highlighting never change AP, state or legal destinations")
  var args=OS.get_cmdline_user_args()
  if not args.is_empty() and DisplayServer.get_name()!="headless":
   await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png(args[0]+"/artillery_v93_zoom_"+str(z)+".png")
 game.map.zoom=1.18
 var target=e.unit_cell(e.state.units[2]);var strength=e.state.units[2].strength
 game.on_cell(target);check(game.target==2 and e.state==before,"first tap only previews")
 game.on_cell(target);check(e.state.units[2].strength<strength and e.state.units[0].ap==4,"second tap fires at unchanged three-PA cost")
 game.map.combat_ttl=0;e.state.units[0].ap=16;e.state.units[0].done=false
 e.pack.map.tiles[e.index(Vector2i(13,8))]="forest";game.refresh()
 check(not game.map.fire_cells.has(target) and not game.map.fire_target_lit(2),"forest-blocked cells are not falsely highlighted")
 e.state.units[0].deployed=false;game.refresh();check(game.map.fire_cells.is_empty() and not game.map.reachable.is_empty(),"limbered battery keeps movement overlay without promising a shot")
 game.on_cell(e.unit_cell(e.state.units[0]));check(game.map.fire_cells.is_empty(),"deselect clears targeting")
 game.playing=false;game.queue_free();await process_frame;await process_frame
 print("V93 ARTILLERY UI ",checks-failures,"/",checks);quit(1 if failures else 0)
