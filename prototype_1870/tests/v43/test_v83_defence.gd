extends "res://tests/v43/test_v75.gd"
const Hard82=preload("res://war_engine/ai/french_hard_v82.gd")
const Hard83=preload("res://war_engine/ai/french_hard_v83.gd")
const Defence83=preload("res://war_engine/ai/french_defence_v83.gd")
const Batteries83=preload("res://war_engine/ai/french_batteries_v83.gd")
const Reserves83=preload("res://war_engine/ai/french_reserves_v83.gd")

func old_brain():
 var a=Hard82.new();a.profiles=profiles;return a

func forest():
 var e=small(["fr_15","fr_17","qg_fr_Raoult","pru_37","pru_38"],[[18,6],[15,5],[15,3],[19,5],[18,4]])
 e.pack.map.tiles[e.unit_cell(e.state.units[0])]="forest"
 return e

func reserve_case():
 var e=small(["fr_8","fr_7","fr_9","fr_14","qg_fr_Pellé","pru_36"],[[11,8],[11,5],[13,10],[18,6],[10,4],[15,12]])
 e.pack.map.tiles[e.index(Vector2i(12,9))]="forest"
 return e

func counter_case():
 var e=small(["fr_8","fr_7","fr_9","fr_14","qg_fr_Pellé","pru_36"],[[12,8],[11,5],[13,10],[18,6],[10,4],[12,9]])
 e.state.units[5].strength=400;e.state.units[5].casualties=e.state.units[5].initial_strength-400;e.state.units[5].morale="shaken"
 return e

func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 # A gun more than one affordable move from a real firing position returns
 # to the front by paid stages; it cannot get a free deployment/shot.
 var e=small(["art_fr_Pellé0","fr_7","pru_36","qg_fr_Pellé"],[[10,0],[11,5],[10,10],[9,0]])
 e.state.units[0].deployed=true
 var view=observed(e);var p=Planning.new(view.pack,view.state);var d=Defence83.new();d.prepare(p,Links.strict_networks(p,0))
 var state=p.state.duplicate(true);var pack=p.pack.duplicate(true);var occupancy=p.planning_occupants.duplicate();var zones=d.assault_zones.duplicate(true)
 check(Batteries83.lane(p,0)==0,"distant battery has no legal projected firing lane at its origin")
 var action=Batteries83.choose(p,d)
 check(not action.is_empty() and action.kind=="limber","silent rear battery begins a paid staged return to a productive position")
 check(p.state==state and p.pack==pack and p.planning_occupants==occupancy,"battery forecasts restore state, pack, deployment, budget, occupancy and variance")
 var brain=bot();action=brain.choose(view)
 check(action.kind=="limber" and action.unit=="art_fr_Pellé0" and dispatch(e,action) and e.state.units[0].ap==12,"integration pays one PA to limber before any movement")
 var shot=false;var activations=1;var cannon_start=e.state.shots
 for step in range(32):
  view=observed(e);var original=view.duplicate(true);action=brain.choose(view)
  if action.kind=="fire" and action.get("unit","")=="art_fr_Pellé0":
   var budget=int(e.state.units[0].ap)
   check(dispatch(e,action) and e.state.units[0].ap==budget-12 and e.state.events[-1].cannon,"returned battery really fires and pays the existing three PA")
   shot=true;break
  check(original==view and dispatch(e,action) and e.validate(e.state),"staged return uses immutable observations and actual native legal orders")
  if action.kind=="end":
   e.end_side();activations+=1
   for n in range(1,e.state.units.size()):
    if int(e.state.units[n].side)==0:e.state.units[n].done=true
 check(shot and activations<=4 and e.state.shots>cannon_start,"multi-activation reposition produces a real cannon contribution within four activations")
 # A productive safe battery is retained, and hidden enemies cannot create
 # a speculative destination or a firing order.
 e=small(["art_fr_Pellé0","fr_7","pru_36","qg_fr_Pellé"],[[10,3],[11,5],[10,9],[9,0]]);e.state.units[0].deployed=true
 view=observed(e);p=Planning.new(view.pack,view.state);d=Defence83.new();d.prepare(p,Links.strict_networks(p,0))
 check(Batteries83.choose(p,d).is_empty() and bot().choose(view).kind=="fire","safe productive battery retains its position and fires")
 view=e.observation(0,[]);p=Planning.new(view.pack,view.state);d=Defence83.new();d.prepare(p,Links.strict_networks(p,0))
 check(Batteries83.choose(p,d).is_empty(),"no unseen enemy creates a projected firing position")
 # Held forest objective, both links still intact, visible rear/flank
 # pressure and narrowing corridor: cover then an actual affordable escape.
 e=forest();view=observed(e);p=Planning.new(view.pack,view.state);d=Defence83.new();d.prepare(p,Links.strict_networks(p,0))
 check(e.state.units[0].supply_ok and e.state.units[0].command_ok and d.flank_alerts.has(0),"closing forest corridor is recognized before either liaison breaks")
 check(old_brain().choose(view).kind=="entrench","V82 baseline digs at the endangered still-connected forest objective")
 brain=bot();action=brain.choose(view)
 if action.kind=="fire":
  check(action.unit=="fr_15" and dispatch(e,action),"covering volley is paid before the short forest escape")
  action=brain.choose(observed(e))
 check(action.kind=="move" and action.unit=="fr_15","V83 releases the garrison before the forest pocket closes")
 var before=int(e.state.units[0].ap);var cost=e.path_cost(action.path,0)
 check(dispatch(e,action) and e.state.units[0].ap==before-cost and e.validate(e.state),"forest escape follows an actual affordable native path")
 var links=Links.strict_report(e,0,Links.strict_networks(e,0))
 check(links.supply_ok and not links.encircled,"escaped forest unit retains a real withdrawal liaison")
 e=small(["fr_15","fr_17","qg_fr_Raoult","pru_37"],[[18,6],[17,5],[15,3],[18,9]])
 view=observed(e);p=Planning.new(view.pack,view.state);d=Defence83.new();d.prepare(p,Links.strict_networks(p,0))
 check(not d.flank_alerts.has(0),"a lone frontal opponent does not evacuate Niederwald")
 # A real spare goes to a covered supporting position, not into the village
 # already occupied by its defender. Other garrisons and firing lanes stay.
 e=reserve_case();view=observed(e);p=Planning.new(view.pack,view.state);d=Defence83.new();d.prepare(p,Links.strict_networks(p,0));state=p.state.duplicate(true);occupancy=p.planning_occupants.duplicate()
 action=Reserves83.support(p,d)
 check(action.get("kind","")=="move" and action.unit=="fr_8" and p.state==state and p.planning_occupants==occupancy,"spare reserve receives a deterministic support mission without planning side effects")
 brain=bot();action=brain.choose(view);check(action.kind=="move" and action.unit=="fr_8" and int(action.path[-1])==e.index(Vector2i(12,9)),"integration chooses the covered Wœrth support position")
 check(dispatch(e,action) and e.state.units[0].ap>=int(e.weapon(0).ap) and e.validate(e.state),"reserve move pays its cost and retains a rifle volley budget")
 check(e.state.units[1].cell==[11,5] and e.state.units[2].cell==[13,10] and e.state.units[3].cell==[18,6],"support move strips none of the three objective defenders")
 # Favorable counter after bombardment versus an explicit V82 decision.
 e=counter_case();view=observed(e);var original=view.duplicate(true)
 check(old_brain().choose(view).kind=="fire","V82 baseline spends this local opportunity on rifle fire")
 action=bot().choose(view)
 check(action.kind=="assault" and action.unit=="fr_8" and action.target=="pru_36" and view==original,"V83 promotes the favorable local counter before rifle PA are consumed")
 check(dispatch(e,action) and e.state.units[0].ap==4 and e.validate(e.state),"counterattack pays three PA and resolves normal defensive reaction and melee")
 check(e.state.units[1].cell==[11,5] and e.state.units[2].cell==[13,10] and e.state.units[3].cell==[18,6],"counter leaves every objective defender in place")
 e=counter_case();e.state.units[0].ap=10;view=observed(e);p=Planning.new(view.pack,view.state);d=Defence83.new();d.prepare(p,Links.strict_networks(p,0));var b=Hard83.new();b.profiles=profiles;b.settings=profiles.hard
 check(Reserves83.counter(p,d,b).is_empty(),"two-and-a-half PA cannot fund an infantry counterattack")
 e=counter_case();e.state.units[5].strength=e.state.units[5].initial_strength;e.state.units[5].casualties=0;e.state.units[5].morale="stable";e.state.units[5].entrenched=true;e.pack.map.tiles[e.unit_cell(e.state.units[5])]="village"
 view=observed(e);p=Planning.new(view.pack,view.state);d=Defence83.new();d.prepare(p,Links.strict_networks(p,0))
 check(Reserves83.counter(p,d,b).is_empty(),"full-strength fortified opponent does not receive a suicidal promoted assault")
 # No new save schema/state: exact roundtrip and reproducible decision.
 e=reserve_case();e.state=JSON.parse_string(JSON.stringify(e.state));e.normalize();var store=Store.new("user://v83.json","v83");var loaded=Rules.new(e.pack)
 check(store.save_game(e) and store.load_game(loaded) and e.state==loaded.state,"V83 supports exact full-state save roundtrip")
 check(bot().choose(observed(e))==bot().choose(observed(loaded)),"same decision after save/load without an unsaved reserve mission")
 print("V83 DEFENSIVE COORDINATION ",checks-failures,"/",checks);quit(1 if failures else 0)
