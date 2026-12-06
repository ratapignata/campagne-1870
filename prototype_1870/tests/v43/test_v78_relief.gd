extends "res://tests/v43/test_v75.gd"
const Relief=preload("res://war_engine/ai/french_garrison_relief.gd")
func relief_fixture():
 var e=small(["fr_8","fr_9","fr_7","fr_14","qg_fr_Pellé","qg_fr_Raoult","pru_36"],[[11,5],[10,4],[13,10],[18,6],[10,1],[17,3],[15,7]])
 e.state.units[1].done=false
 e.state.units[0].strength=500;e.state.units[0].casualties=int(e.state.units[0].initial_strength)-500;e.state.units[0].morale="shaken";e.state.units[0].ap=8;e.state.units[0].entrenched=true
 e.pack.map.tiles[e.unit_cell(e.state.units[0])]="village"
 e.refresh_support();e.refresh_intel()
 return e
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var e=relief_fixture();var view=observed(e);var original=view.duplicate(true);var p=Planning.new(view.pack,view.state);var d=Defence.new();d.prepare(p,Links.strict_networks(p,0));var state=p.state.duplicate(true);var occupants=p.planning_occupants.duplicate(true)
 var next=Relief.reserve(p,d,p.unit_cell(p.state.units[0]),0)
 print("RELIEF RESERVE ",next)
 check(not next.is_empty() and next.unit=="fr_9","fresh local infantry has a legal paid entry path with the native digging budget left")
 if next.is_empty():quit(1);return
 check(p.state==state and p.planning_occupants==occupants and view==original,"counterfactual vacancy restores all planning state and occupancy")
 var brain=bot();var action=brain.choose(view)
 print("RELIEF RETIRE ",action)
 check(action.kind=="move" and action.unit=="fr_8" and view==original,"worn objective garrison retires only after a fresh replacement is verified")
 if action.kind!="move":quit(1);return
 var cost=e.path_cost(action.path,0)
 check(dispatch(e,action) and e.state.units[0].ap==8-cost and e.validate(e.state),"retirement pays real movement and preserves legal native state")
 check(e.unit_at(e.objective_cell(e.pack.objectives[0]))<0 and e.state.objective_owners.froeschwiller==0,"objective is briefly vacant within own activation without awarding control to the enemy")
 e.state=JSON.parse_string(JSON.stringify(e.state));e.normalize();var store=Store.new("user://v78_relief.json","v78");var loaded=Rules.new(e.pack)
 check(store.save_game(e) and store.load_game(loaded) and e.state==loaded.state,"mid-relief save roundtrips in the unchanged format")
 action=bot().choose(observed(e));var resumed=bot().choose(observed(loaded))
 print("RELIEF ENTER ",action)
 check(action==resumed and action.kind=="move" and action.unit=="fr_9","vacancy is filled deterministically even with a new controller after loading")
 if action.kind!="move":quit(1);return
 cost=e.path_cost(action.path,1)
 check(dispatch(e,action) and e.state.units[1].ap==16-cost and e.state.units[1].cell==[11,5] and e.validate(e.state),"fresh infantry takes the actual objective at native cost")
 check(e.state.units[1].ap>=int(e.pack.rules.entrenchment.ap),"relief leaves the existing two-PA entrenchment opportunity")
 # The actual small 700-man unit is not enlarged; a different real regiment
 # takes its place, preserving total forces and both native movement payments.
 e=small(["fr_1","fr_9","fr_7","fr_14","qg_fr_Ducrot","qg_fr_Pellé","qg_fr_Raoult","pru_36"],[[11,5],[10,4],[13,10],[18,6],[9,1],[10,1],[17,3],[15,7]])
 e.state.units[1].done=false;e.pack.map.tiles[e.unit_cell(e.state.units[0])]="village"
 var initial_force=e.initial_force(0);brain=bot();action=brain.choose(observed(e))
 if action.kind=="fire":
  check(action.unit=="fr_1" and dispatch(e,action) and e.validate(e.state),"small garrison may pay a covering volley before its already planned relief")
  action=brain.choose(observed(e))
 check(e.state.units[0].initial_strength==700 and action.kind=="move" and action.unit=="fr_1","undersized real 700-man garrison can yield the high-value point to a larger local regiment")
 if action.kind=="move" and action.unit=="fr_1":
  check(dispatch(e,action),"small original garrison retires legally")
  action=brain.choose(observed(e))
  check(action.kind=="move" and action.unit=="fr_9" and dispatch(e,action) and e.state.units[1].cell==[11,5],"real 2000-man reserve fills the point")
  check(e.initial_force(0)==initial_force and e.state.units[0].strength==700 and e.state.units[1].strength==2000 and e.validate(e.state),"relief creates no men, losses, PA or military bonus")
 e=relief_fixture();e.state.units[1].ap=0;view=observed(e);p=Planning.new(view.pack,view.state);d=Defence.new();d.prepare(p,Links.strict_networks(p,0))
 check(Relief.choose(p,d).is_empty(),"no evacuation masquerading as relief when the replacement has no PA")
 e=relief_fixture();e.state.units[0].strength=e.state.units[0].initial_strength;e.state.units[0].casualties=0;e.state.units[0].morale="stable";view=observed(e);p=Planning.new(view.pack,view.state);d=Defence.new();d.prepare(p,Links.strict_networks(p,0))
 check(Relief.choose(p,d).is_empty(),"healthy adequately sized garrison is not needlessly rotated")
 e=relief_fixture();e.state.units[1].cell=[13,10];e.state.units[2].cell=[25,18];e.refresh_support();view=observed(e);p=Planning.new(view.pack,view.state);d=Defence.new();d.prepare(p,Links.strict_networks(p,0))
 check(Relief.choose(p,d).is_empty(),"another actual objective garrison cannot be borrowed for relief")
 e=relief_fixture();view=observed(e);var twin=view.duplicate(true);view.state.ai_difficulty="medium";twin.state.ai_difficulty="hard";var old=NormalV75.new();old.profiles=profiles
 check(bot().choose(view)==old.choose(twin),"Normal still returns exactly the independent V75 order")
 # A cut known from the own-unit report must not disappear just because
 # its hidden cause is absent from the observed planning board.
 e=relief_fixture();view=observed(e);view.state.units[0].supply_ok=false;p=Planning.new(view.pack,view.state);d=Defence.new();d.prepare(p,Links.strict_networks(p,0))
 check(d.origin_links[0].unknown_supply and Relief.choose(p,d).is_empty(),"no relief into an own objective already known to be unsupplied under fog")
 e=relief_fixture();view=observed(e);view.state.units[0].command_ok=false;p=Planning.new(view.pack,view.state);d=Defence.new();d.prepare(p,Links.strict_networks(p,0))
 check(d.origin_links[0].unknown_command and Relief.choose(p,d).is_empty(),"same command group cannot pretend to restore an unexplained command cut merely by swapping its garrison")
 print("V78 GARRISON RELIEF ",checks-failures,"/",checks);quit(1 if failures else 0)
