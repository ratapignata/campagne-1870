extends "res://tests/v43/test_v89_positions.gd"
const H90=preload("res://war_engine/ai/french_hard_v90.gd")
const R90=preload("res://war_engine/ai/french_retreat_v90.gd")
const D90=preload("res://war_engine/ai/french_depth_v90.gd")
const B90=preload("res://war_engine/ai/french_batteries_v90.gd")
func plan90(e):
 var v=observed(e);var p=Planning.new(v.pack,v.state);var h=H90.new();h.profiles=profiles;h.settings=profiles.hard
 return {"e":p,"d":h.current_defence(p),"h":h}
func group_case():
 var e=small(["fr_15","fr_12","qg_fr_Raoult","pru_37","pru_38","pru_39","fr_7","fr_9","fr_14"],[[14,6],[12,3],[11,3],[10,7],[12,5],[15,7],[11,5],[13,10],[18,6]])
 e.pack.map.tiles[e.unit_cell(e.state.units[0])]="forest";e.state.units[0].entrenched=true;e.refresh_support(false);e.refresh_intel();return e
func depth_case():
 var e=small(["fr_12","fr_7","fr_9","fr_14","qg_fr_Raoult","qg_fr_Pellé","pru_36","fr_2","qg_fr_Ducrot"],[[8,4],[11,5],[13,10],[18,6],[8,2],[10,2],[14,6],[5,1],[5,0]])
 for at in [[9,4],[10,4],[10,5]]:e.pack.map.tiles[e.index(Vector2i(at[0],at[1]))]="forest"
 e.refresh_support(false);e.refresh_intel();return e
func return_case():
 var e=small(["art_fr_Pellé0","fr_8","fr_7","fr_9","fr_14","qg_fr_Pellé","pru_36"],[[5,5],[8,6],[11,5],[13,10],[18,6],[5,2],[13,7]])
 e.state.units[0].deployed=true;e.refresh_support(false);e.refresh_intel();return e
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var e=group_case();var p=plan90(e);var before=p.e.state.duplicate(true);var occ=p.e.planning_occupants.duplicate();var a=R90.choose(p.e,p.d)
 check(p.d.withdraw90.has(0) and p.d.screens90.has(1),"observed pincer assigns a nearby genuinely commanded rear screen")
 check(a.get("v90_group_retreat",false) and p.e.state==before and p.e.planning_occupants==occ,"cohesive retreat forecasts change no state or occupancy")
 var view=observed(e);before=view.duplicate(true);a=bot().choose(view);var ap=int(e.state.units[0].ap);var cost=e.path_cost(a.path,0)
 check(view==before and a.get("v90_group_retreat",false) and a.unit=="fr_15","whole Hard controller selects the supported retreat")
 check(dispatch(e,a) and e.state.units[0].ap==ap-cost and e.validate(e.state),"supported retreat pays exact native AP")
 check(e.distance(e.unit_cell(e.state.units[0]),e.unit_cell(e.state.units[1]))<=2 and e.state.units[0].command_ok and e.state.units[0].supply_ok,"paid retreat ends by real friendly support with both liaisons")
 check(e.state.units[1].cell==[12,3] and not e.state.units[0].entrenched,"screen stays in place and retreat loses its old entrenchment normally")
 p=plan90(e);check(p.d.screens90.has(1),"screen is reconstructed after a paid pre-emptive retreat even without a past actual supply cut")
 # Native supply interruption retains the screen even though the isolation
 # counter resets on reconnection; no new AI save field is introduced.
 e=group_case();e.state.units[0].cell=[13,5];e.state.units[0].isolation_turns=1;e.state.units[0].supply_interrupted=true;e.refresh_support(false);p=plan90(e)
 check(p.d.screens90.has(1),"recent native isolation keeps the rear screen during regrouping")
 var saved=p.e.state.duplicate(true);var order=p.h.optional_order(p.e,p.d,func():return {"kind":"move","unit":"fr_12"} if p.e.can_act(1) else {})
 check(order.is_empty() and p.e.state==saved,"optional assignments cannot steal the screen and restore every flag")
 e=depth_case();p=plan90(e);before=p.e.state.duplicate(true);occ=p.e.planning_occupants.duplicate();a=D90.choose(p.e,p.d)
 check(a.get("v90_major_depth",false) and a.unit=="fr_12" and p.e.state==before and p.e.planning_occupants==occ,"fresh spare stages a covered second line without planning mutations")
 a=bot().choose(observed(e));ap=int(e.state.units[0].ap);cost=e.path_cost(a.path,0)
 check(a.get("v90_major_depth",false) and dispatch(e,a) and e.state.units[0].ap==ap-cost and e.state.units[0].ap>=int(e.weapon(0).ap),"actual major-point reserve pays movement and retains a full native volley")
 check(e.state.units[1].cell==[11,5] and e.state.units[2].cell==[13,10] and e.state.units[3].cell==[18,6],"major reserve strips no held objective")
 p=plan90(e);check(p.d.depth90.has(0) and D90.choose(p.e,p.d).is_empty(),"one fresh covered second-line formation is enough")
 check(e.distance(e.unit_cell(e.state.units[0]),e.objective_cell(p.d.goals.filter(func(g):return int(g.points)==3)[0]))<=2 and e.state.units[0].command_ok and e.state.units[0].supply_ok,"depth remains close to the major point and connected")
 e=depth_case();e.state.owner=1;e.state.objective_owners["froeschwiller"]=1;p=plan90(e)
 check(D90.choose(p.e,p.d).is_empty() and p.d.depth90.is_empty(),"loss of the major objective releases its optional reserve")
 e=depth_case();e.state.units[0].formation="column";p=plan90(e);a=D90.choose(p.e,p.d)
 check(a.is_empty() or int(e.state.units[0].ap)-e.path_cost(a.path,0)>=int(e.weapon(0).ap)+int(e.pack.rules.formations.change_ap),"column reserve also pays its native formation-change budget before a future volley")
 e=return_case();p=plan90(e);before=p.e.state.duplicate(true);occ=p.e.planning_occupants.duplicate();a=B90.choose(p.e,p.d)
 check(e.fire_status(0,6)!="ok" and a.get("v90_battery_return",false),"silent battery finds a genuinely productive screened destination")
 check(p.e.state==before and p.e.planning_occupants==occ,"battery forecasts restore AP deployment flags position and occupancy")
 var brain=bot();a=brain.choose(observed(e));ap=int(e.state.units[0].ap)
 check(a.kind=="limber" and dispatch(e,a) and e.state.units[0].ap==ap-int(e.weapon(0).deployment_ap),"gun pays its native limber cost")
 a=brain.choose(observed(e));ap=int(e.state.units[0].ap);cost=e.path_cost(a.path,0)
 check(a.kind=="move" and dispatch(e,a) and e.state.units[0].ap==ap-cost and e.state.units[0].ap>=int(e.weapon(0).deployment_ap),"gun really moves and retains paid deployment budget")
 a=brain.choose(observed(e));check(a.kind=="deploy" and dispatch(e,a) and e.state.units[0].ap==0,"returned gun deploys without any free PA or same-turn shot")
 e.end_side();e.end_side();a=brain.choose(observed(e));ap=int(e.state.units[0].ap)
 check(a.kind=="fire" and a.unit=="art_fr_Pellé0" and dispatch(e,a) and e.state.units[0].ap==ap-12 and e.state.events[-1].cannon,"repositioned battery really fires on its next activation at three PA")
 p=plan90(e);check(B90.choose(p.e,p.d).is_empty(),"productive safe gun does not drift after firing")
 e.state=JSON.parse_string(JSON.stringify(e.state));e.normalize();var store=Store.new("user://v90.json","v90");var loaded=Rules.new(e.pack)
 check(store.save_game(e) and store.load_game(loaded) and loaded.state==e.state,"new doctrine uses the unchanged complete native save schema")
 check(bot().choose(observed(e))==bot().choose(observed(loaded)),"same return-to-fire decision after save/load")
 e=group_case();view=e.observation(0,[]);view.state.units=view.state.units.filter(func(u):return int(u.side)==0);view.pack.units=view.state.units.duplicate(true)
 var planning=Planning.new(view.pack,view.state);var h=H90.new();h.profiles=profiles;h.settings=profiles.hard;var d=h.current_defence(planning)
 check(d.withdraw90.is_empty() and B90.choose(planning,d).is_empty(),"hidden enemies cannot invent a pincer or a gun target")
 e=depth_case();e.state.ai_difficulty="medium";view=observed(e);var frozen=load("res://war_engine/ai/v75_normal_ai.gd").new();frozen.profiles=profiles
 check(bot().choose(view)==frozen.choose(view) and is_equal_approx(e.french_fire_received_factor(),.85),"Normal remains frozen V75 with fifteen percent protection")
 e.state.ai_difficulty="hard";check(is_equal_approx(e.french_fire_received_factor(),.75),"Hard protection stays twenty-five percent")
 print("V90 COHESION MAJOR DEPTH AND RETURN TO FIRE ",checks-failures,"/",checks);quit(1 if failures else 0)

# Historical policy reference; do not conflate this with the active V91 route.
func bot():
 var a=AI.new();a.profiles=profiles
 a.french_hard_brain=H90.new()
 a.french_hard_brain.profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles_v75.json"))
 return a
