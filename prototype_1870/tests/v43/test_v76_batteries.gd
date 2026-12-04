extends "res://tests/v43/test_v75.gd"
const Previous75=preload("res://tests/reference_v75/tactical_ai.gd")
const Safety=preload("res://war_engine/ai/french_battery_safety.gd")
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var e=small(["art_fr_Pellé0","fr_7","fr_9","fr_14","qg_fr_Pellé","pru_37"],[[14,9],[11,5],[13,10],[18,6],[11,3],[13,11]])
 e.state.units[0].deployed=true;e.state.units[5].strength=800;e.state.units[5].casualties=2100
 var view=observed(e);var before=view.duplicate(true);var old=Previous75.new();old.profiles=profiles;var baseline=old.choose(view);var brain=bot();var action=brain.choose(view)
 print("WEAK INFANTRY GUN ",baseline," -> ",action)
 check(baseline.kind=="limber" and baseline.unit=="art_fr_Pellé0","V75 already attempts a retreat here; compare the explicit native assault diagnosis and route")
 var p=Planning.new(view.pack,view.state);var d=Defence.new();d.prepare(p,Links.strict_networks(p,0));var snapshot=p.state.duplicate(true);var cache=p.planning_occupants.duplicate(true)
 check(Safety.assault_exposed(p,d,0,p.unit_cell(p.state.units[0])) and p.state==snapshot and p.planning_occupants==cache,"native current enemy power exposes the gun without changing planning state")
 var enemy=Rules.new(e.pack,e.state.duplicate(true));enemy.normalize();enemy.state.side=1
 check(enemy.move(5,[343,344,314])=="moved" and enemy.assault_status(5,0)=="ok","wounded regiment can really pay the road approach and infantry assault")
 check(action.kind=="limber" and action.unit=="art_fr_Pellé0" and view==before and dispatch(e,action),"V76 reserves the gun activation for a real escape instead of the risky shot")
 check(e.state.units[0].ap==12 and not e.state.units[0].deployed,"limber still pays one PA")
 action=brain.choose(observed(e));check(action.kind=="move" and action.unit=="art_fr_Pellé0" and dispatch(e,action),"queued gun evacuation executes with native movement costs")
 view=observed(e);p=Planning.new(view.pack,view.state);d=Defence.new();d.prepare(p,Links.strict_networks(p,0))
 check(not Safety.assault_exposed(p,d,0,p.unit_cell(p.state.units[0])) and e.validate(e.state),"battery reaches a legal position outside the observed native assault zone")
 # Friendly transit is legal but must not overwrite the occupancy cache.
 e=small(["art_fr_Pellé0","fr_7","pru_37","qg_fr_Pellé"],[[13,11],[14,11],[10,17],[11,11]])
 view=observed(e);p=Planning.new(view.pack,view.state);d=Defence.new();d.prepare(p,Links.strict_networks(p,0));snapshot=p.state.duplicate(true);cache=p.planning_occupants.duplicate(true)
 var reach=p.reach(0);var target=p.index(Vector2i(14,10));var route=load("res://war_engine/ai/french_sector_plan.gd").move_order(p,0,target,reach)
 check(route.path.has(p.index(Vector2i(14,11))),"native cheapest road route genuinely crosses a friendly infantry hex")
 Safety.route_exposure(p,d,0,route.path)
 check(p.state==snapshot and p.planning_occupants==cache,"battery route forecasts preserve friendly transit entries, cells, AP and entrenchments")
 # An additional observed enemy invalidates a cached relocation; never blindly
 # carry the old destination into an assault zone after a new discovery.
 e=small(["art_fr_Pellé0","fr_7","pru_37","qg_fr_Pellé"],[[10,5],[11,5],[10,7],[9,2]])
 brain=bot();var dest=e.index(Vector2i(10,6));brain.relocation={"unit":"art_fr_Pellé0","path":[e.unit_cell(e.state.units[0]),dest],"turn":e.state.turn,"side":e.state.side,"ap":16}
 action=brain.choose(observed(e))
 check(not (action.kind=="move" and action.get("unit","")=="art_fr_Pellé0" and int(action.path[-1])==dest),"newly threatened relocation endpoint is rechecked before executing the gun move")
 # The former two-hex escort would stand directly in the only cannon lane.
 e=small(["art_fr_Pellé0","fr_8","fr_7","fr_9","fr_14","pru_36","qg_fr_Pellé"],[[12,6],[12,5],[11,5],[13,10],[18,6],[14,6],[9,2]])
 e.state.units[0].deployed=true;e.state.units[1].done=false
 view=observed(e);p=Planning.new(view.pack,view.state);d=Defence.new();snapshot=p.state.duplicate(true);d.prepare(p,Links.strict_networks(p,0))
 var screen=load("res://war_engine/ai/french_sector_plan.gd").cover_battery(p,d)
 check(screen.is_empty() and p.state==snapshot,"reject the only escort position when it would silence the useful cannon")
 check(p.fire_status(0,5)=="ok","refused blocking escort leaves the original cannon lane available")
 print("V76 BATTERY SAFETY ",checks-failures,"/",checks);quit(1 if failures else 0)
