extends "res://tests/v43/simulate_v88_pincer.gd"
const Baseline89=preload("res://war_engine/ai/french_hard_v89.gd")
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var args=OS.get_cmdline_user_args()
 if args.is_empty():printerr("Expected output path, optionally v89");quit(1);return
 var e=sector();var brain=Baseline89.new() if args.size()>1 and args[1]=="v89" else bot()
 brain.profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles_v75.json")) if args.size()>1 and args[1]=="v89" else profiles
 var result={"protocol":"Synthetic 21-unit sector, active Prussian flanking waypoints with native combat, eight chronological turns 6–13. Explicit fully observed fixture, not the player's replay and not a complete 95-unit battle.","initial_hash":JSON.stringify(e.state).sha256_text(),"phases":[],"actions":[]}
 for phase_index in range(16):
  var turn=int(e.state.turn);var side=int(e.state.side);var ended=false
  for step in range(250):
   var view=observed(e) if side==0 else {};var before=view.duplicate(true);var a=brain.choose(view) if side==0 else prussian_order(e)
   check(view==before,"immutable observation");check(dispatch(e,a) and e.validate(e.state),"native order");result.actions.append({"turn":turn,"side":side,"action":a})
   if a.kind=="end":ended=true;break
   if failures>0:break
  check(ended,"sector phase completes");var cut=[];var enclosed=[];var dug=0
  for n in range(e.state.units.size()):
   var u=e.state.units[n]
   if int(u.side)!=0 or not e.alive(n) or e.headquarters(n) or e.artillery(n) or e.cavalry(n):continue
   if not u.command_ok and not u.supply_ok:cut.append(u.id)
   if u.encircled:enclosed.append(u.id)
   if u.entrenched:dug+=1
  result.phases.append({"turn":turn,"side":side,"cut":cut,"enclosed":enclosed,"dug":dug,"losses":[e.losses(0),e.losses(1)],"French_prisoners":e.prisoners(0),"objectives":e.state.objective_owners.duplicate()})
  print("V90 SECTOR ",turn,"/",side," cut=",cut.size()," dug=",dug)
  if failures>0:break
 result.checks=checks;result.failures=failures;result.complete=result.phases.size()==16 and failures==0
 var f=FileAccess.open(args[0],FileAccess.WRITE);f.store_string(JSON.stringify(result,"  "));f.close();quit(0 if result.complete else 1)
