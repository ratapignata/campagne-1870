extends "res://tests/v43/test_cavalry_eastern_edge.gd"
const H91=preload("res://war_engine/ai/french_hard_v91.gd")
const Base85=preload("res://war_engine/ai/french_hard_v85.gd")
const Model85=preload("res://war_engine/ai/french_defence_v85.gd")
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var e=small(["fr_9","art_fr_Pellé0","pru_36","qg_fr_Pellé"],[[10,3],[20,8],[10,7],[9,0]])
 var brain=bot();var old=Base85.new();old.profiles=profiles;var view=observed(e);var before=view.duplicate(true);var a=brain.choose(view)
 check(brain.french_hard_brain is Base85 and brain.french_hard_brain.get_script()==load("res://war_engine/ai/french_hard_v95.gd"),"active French Hard V95 retains the V91 child of V85")
 var planning=Planning.new(view.pack,view.state);var d=brain.french_hard_brain.current_defence(planning)
 check(d is Model85 and d.get_script()==load("res://war_engine/ai/french_defence_v93.gd"),"V93 extends the V85/V88 productive-battery model with global encirclement planning")
 var canonical=a.duplicate(true);canonical.erase("v95_stationary_fire")
 check(canonical==old.choose(view) and a.kind=="fire" and a.unit=="fr_9" and view==before,"unmodified V85 four-hex volley priority and immutable input")
 for k in range(2):
  a=brain.choose(observed(e));check(a.kind=="fire" and a.unit=="fr_9" and dispatch(e,a) and e.validate(e.state),"two real paid rifle salvos precede the unrelated gun's travel")
 check(e.state.units[0].ap==0 and e.state.units[1].ap==16,"rifle volleys pay all four PA without borrowing another unit's budget")
 e=small(["fr_9","fr_7","fr_8","fr_14","pru_36","qg_fr_Pellé","fr_12"],[[10,5],[11,5],[13,10],[18,6],[10,9],[9,2],[8,2]])
 e.state.units[0].entrenched=true;e.state.units[4].strength=1200;e.state.units[4].casualties=1700
 for c in [[10,5],[10,7],[9,5],[11,6]]:e.pack.map.tiles[e.index(Vector2i(c[0],c[1]))]="forest"
 brain=bot();a=brain.choose(observed(e));var stage_cost=e.path_cost(a.path,0) if a.has("path") else -1
 check(a.kind=="move" and a.unit=="fr_9" and dispatch(e,a) and e.state.units[0].ap==16-stage_cost and not e.state.units[0].entrenched,"silent dug spare opens a V85 firing lane instead of being held idle")
 e.end_side();e.end_side()
 for n in range(1,e.state.units.size()):
  if int(e.state.units[n].side)==0:e.state.units[n].done=true
 brain=bot();var contributed=false;var firing_cell=e.state.units[0].cell.duplicate()
 for k in range(3):
  a=brain.choose(observed(e));var native_order=a.kind in ["formation","entrench","fire"] and a.get("unit","")=="fr_9"
  check(native_order and dispatch(e,a) and e.validate(e.state) and e.state.units[0].cell==firing_cell,"next activation pays native preparation or fire without abandoning the new lane")
  if a.kind=="fire":contributed=true;break
 check(contributed,"paid staging produces a real rifle volley on the next activation")
 e=small(["fr_9","fr_7","fr_14","qg_fr_Pellé","pru_36"],[[13,10],[11,5],[18,6],[11,8],[25,18]])
 brain=bot();a=brain.choose(observed(e));check(a.kind=="entrench" and dispatch(e,a) and e.state.units[0].ap==8 and e.state.units[0].cell==[13,10],"Woerth holds and actually digs with the native two PA")
 e=small(["fr_9","pru_36","qg_fr_Pellé","fr_7","fr_10","fr_14"],[[10,3],[10,7],[9,0],[11,5],[13,10],[18,6]])
 e.pack.map.tiles[e.unit_cell(e.state.units[0])]="forest";brain=bot();a=brain.choose(observed(e))
 check(a.kind=="fire" and dispatch(e,a) and e.state.units[0].ap==8,"V85 firing priority is preserved in a forest already in contact")
 a=brain.choose(observed(e));check(a.kind=="fire" and dispatch(e,a) and e.state.units[0].ap==0,"second four-hex volley remains payable from the same forest")
 e=small(["fr_9","fr_7","fr_10","fr_14","qg_fr_Pellé","pru_36"],[[9,5],[11,5],[13,10],[18,6],[9,2],[25,18]])
 e.pack.map.tiles[e.unit_cell(e.state.units[0])]="forest";brain=bot();a=brain.choose(observed(e))
 check(a.kind=="entrench" and a.unit=="fr_9" and dispatch(e,a) and e.state.units[0].ap==8,"quiet covered support post really digs before optional travel")
 a=brain.choose(observed(e));check(not (a.kind=="move" and a.get("unit","")=="fr_9") and e.state.units[0].entrenched,"optional work cannot immediately erase the quiet forest fieldwork")
 e=small(["fr_8","fr_7","fr_9","fr_14","qg_fr_Pellé","pru_36"],[[12,8],[11,5],[13,10],[18,6],[10,4],[12,9]])
 e.state.units[5].strength=400;e.state.units[5].casualties=2500;a=bot().choose(observed(e))
 check(a.kind=="assault" and a.unit=="fr_8" and dispatch(e,a) and e.state.units[0].ap==4 and e.validate(e.state),"favorable local counter uses the V88 helper and native three-PA assault")
 e=battery87();brain=bot();a=brain.choose(observed(e));check(a.kind=="fire" and a.unit=="art_fr_Pellé0" and dispatch(e,a) and e.state.units[0].ap==4,"productive gun fires at three PA before optional movement")
 var at=e.state.units[0].cell.duplicate()
 for k in range(20):
  a=brain.choose(observed(e));check(dispatch(e,a) and e.state.units[0].cell==at and e.state.units[0].deployed,"safe productive battery retains its firing position")
  if a.kind=="end":break
 e.end_side();a=brain.choose(observed(e));check(a.kind=="fire" and a.unit=="art_fr_Pellé0" and dispatch(e,a),"same gun fires again next native activation without limber travel")
 e=world(true);brain=bot();a=brain.choose(observed(e));check(a.kind=="move" and a.get("eastern_cavalry_interception",false) and dispatch(e,a),"observed marching gun receives the V88 paid interception")
 var actor=e.unit_index(a.unit);var ap=int(e.state.units[actor].ap);a=brain.choose(observed(e));check(a.kind=="assault" and dispatch(e,a) and e.state.units[actor].ap==ap-8 and e.state.events[-1].kind=="charge","V88 continuation really charges for two PA")
 e=small(["qg_fr_Pellé","fr_9","fr_10","pru_36"],[[8,0],[20,3],[20,4],[25,18]])
 planning=Planning.new(observed(e).pack,observed(e).state);var h=H91.new();h.profiles=profiles;h.settings=profiles.hard;d=h.current_defence(planning);before=planning.state.duplicate(true);var occ=planning.planning_occupants.duplicate();a=h.Corridors88.headquarters(planning,d)
 check(a.kind=="move" and planning.state==before and planning.planning_occupants==occ,"HQ support forecast changes no game state or occupancy")
 ap=int(e.state.units[0].ap);var cost=e.path_cost(a.path,0);check(dispatch(e,a) and e.state.units[0].ap==ap-cost and e.state.units[1].command_ok and e.state.units[2].command_ok,"HQ group-support move pays native AP and restores real command")
 e=world();brain=bot();view=e.observation(0,[]);view.state.units=view.state.units.filter(func(u):return int(u.side)==0);view.pack.units=view.state.units.duplicate(true);before=view.duplicate(true);a=brain.choose(view)
 check(a.kind!="assault" and a.kind!="fire" and view==before,"no target is invented outside the authorized observation")
 e=battery87();e.state=JSON.parse_string(JSON.stringify(e.state));e.normalize();var store=Store.new("user://v91.json","v91");var loaded=Rules.new(e.pack)
 check(store.save_game(e) and store.load_game(loaded) and e.state==loaded.state,"V91 uses the unchanged complete save schema")
 check(bot().choose(observed(e))==bot().choose(observed(loaded)),"same decision reconstructs after a full save load")
 e.state.ai_difficulty="medium";view=observed(e);var frozen=load("res://war_engine/ai/v75_normal_ai.gd").new();frozen.profiles=profiles
 check(bot().choose(view)==frozen.choose(view) and is_equal_approx(e.french_fire_received_factor(),.85),"Normal remains frozen V75 with fifteen percent protection")
 e=Rules.new(data);e.new_game(1,"hard");check(is_equal_approx(e.french_fire_received_factor(),.75) and e.battle_turn_limit()==20 and e.initial_force(1)==95000,"Hard twenty-five percent, twenty turns and German manpower unchanged")
 check(int(ProjectSettings.get_setting("application/config/android_version_code"))==46 and ProjectSettings.get_setting("application/config/version")=="0.8.95","export build metadata identifies V95")
 print("V91 V85 BASE AND SELECTED V88 ACQUISITIONS ",checks-failures,"/",checks);quit(1 if failures else 0)

func bot():
 var a=AI.new();a.profiles=profiles;return a
