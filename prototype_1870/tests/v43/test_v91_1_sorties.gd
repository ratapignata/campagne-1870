extends "res://tests/v43/test_v91_defence.gd"
const Fixed=preload("res://war_engine/ai/french_hard_v91_1.gd")
const Guard=preload("res://war_engine/ai/french_sortie_safety.gd")
func fixed():
 var b=AI.new();b.profiles=profiles;return b
func ambush(cover: bool=true):
 var e=small(["fr_29","art_pr_Schachtmeyer0","qg_fr_Lartigue","pru_36","pru_37"],[[23,8],[23,9],[19,3],[25,5],[27,9]])
 e.state.units[2].done=true
 if cover:e.pack.map.tiles[e.index(Vector2i(21,7))]="forest"
 e.refresh_support(false);e.refresh_intel();return e
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var e=ambush();var view=observed(e);var before=view.duplicate(true);var old=H91.new();old.profiles=profiles;var old_action=old.choose(view)
 check(e.validate(e.state) and old_action.kind=="assault" and old_action.target=="art_pr_Schachtmeyer0","V91 really chooses the favorable charge in the reproducible pincer fixture")
 var p=Planning.new(view.pack,view.state);var n=p.unit_index("fr_29");var occupancy=p.planning_occupants.duplicate();var state=p.state.duplicate(true)
 check(p.action_budget(p.state.units[3])==16 and Guard.viable(Guard.report(p,n)),"current links and three exits work, with the native four-PA enemy budget")
 check(not Guard.permits(p,n,old_action),"a favorable immediate charge is rejected when an observed legal flank move can close its retreat")
 check(p.state==state and p.planning_occupants==occupancy,"failed/successful-attack and enemy-move forecasts restore all state and occupancy")
 var brain=fixed();var a=brain.choose(view)
 print("SAFE ORDER ",a)
 check(brain.french_hard_brain is Fixed and view==before,"the actual French Hard dispatcher runs the guard without mutating its observation")
 check(a.kind=="move" and a.get("v911_safe_withdrawal",false),"already exposed cavalry receives a real return toward forest cover instead of another charge")
 if a.kind!="move":quit(1);return
 var ap=int(e.state.units[n].ap);var cost=e.path_cost(a.path,n)
 check(dispatch(e,a) and e.state.units[n].ap==ap-cost and e.validate(e.state),"return pays the native route and cannot teleport or create PA")
 var near_cover=e.pack.map.tiles[e.unit_cell(e.state.units[n])]=="forest"
 for next in e.neighbours(e.unit_cell(e.state.units[n])):
  if e.pack.map.tiles[next]=="forest":near_cover=true
 check(near_cover and not e.state.units[n].encircled,"the returned regiment actually reaches cover with an open native retreat")
 e=small(["fr_29","art_pr_Schachtmeyer0","qg_fr_Lartigue","pru_36"],[[23,8],[23,9],[19,3],[25,5]])
 e.state.units[2].done=true;e.pack.map.tiles[e.index(Vector2i(21,7))]="forest"
 view=observed(e);p=Planning.new(view.pack,view.state);state=p.state.duplicate(true);occupancy=p.planning_occupants.duplicate()
 check(e.validate(e.state) and Guard.viable(Guard.report(p,0)),"one mobile enemy and the surviving gun still leave legal exits now")
 check(not Guard.permits(p,0,{"kind":"assault","unit":"fr_29","target":"art_pr_Schachtmeyer0"}) and p.state==state and p.planning_occupants==occupancy,"one observed mobile unit plus a surviving battery can already close the landing or failure corridor")
 e=world(true);brain=fixed();view=observed(e);before=view.duplicate(true);a=brain.choose(view)
 check(a.kind=="move" and a.get("eastern_cavalry_interception",false) and view==before,"isolated marching artillery remains a legitimate paid interception")
 n=e.unit_index(a.unit);ap=int(e.state.units[n].ap);cost=e.path_cost(a.path,n)
 check(dispatch(e,a) and e.state.units[n].ap==ap-cost,"the safe interception pays its approach")
 var store=Store.new("user://v911_approach.json","v911");var loaded=Rules.new(e.pack)
 check(store.save_game(e) and store.load_game(loaded) and JSON.parse_string(JSON.stringify(e.state))==JSON.parse_string(JSON.stringify(loaded.state)),"interception state roundtrips through the unchanged full save schema")
 a=brain.choose(observed(e));var comparison=Rules.new(e.pack,JSON.parse_string(JSON.stringify(e.state)));ap=int(e.state.units[n].ap)
 check(a.kind=="assault" and a.target=="art_pr_Schachtmeyer0","safe approach still continues as a native charge")
 check(dispatch(e,a) and dispatch(comparison,a) and JSON.parse_string(JSON.stringify(e.state))==JSON.parse_string(JSON.stringify(comparison.state)) and e.state.units[n].ap==ap-8,"charge remains two PA with exactly the native combat result and no forced rout")
 e=small(["fr_9","qg_fr_Pellé","pru_36","pru_37","art_pr_Schachtmeyer0"],[[20,7],[19,3],[25,5],[27,9],[23,9]])
 e.pack.map.tiles[e.unit_cell(e.state.units[0])]="forest";e.state.units[0].entrenched=true;e.state.units[1].done=true;e.refresh_support(false);e.refresh_intel()
 view=observed(e);p=Planning.new(view.pack,view.state);var at=p.index(Vector2i(23,8));var reach=p.reach(0)
 check(reach.costs.has(at),"infantry departure from the wood is affordable under the real movement rules")
 var sortie=Guard.Sector.move_order(p,0,at,reach);state=p.state.duplicate(true);occupancy=p.planning_occupants.duplicate()
 var permit=Guard.permits(p,0,sortie)
 check(not permit and p.state==state and p.planning_occupants==occupancy,"infantry also refuses the exposed plain destination without changing terrain rules")
 e=small(["fr_9","qg_fr_Pellé","pru_36","pru_37"],[[20,7],[17,3],[22,4],[24,7]])
 e.pack.map.tiles[e.unit_cell(e.state.units[0])]="forest";e.state.units[0].entrenched=true;e.state.units[1].done=true
 brain=fixed();view=observed(e);before=view.duplicate(true);a=brain.choose(view)
 check(a.kind=="fire" and a.unit=="fr_9" and view==before,"woodland infantry keeps an available volley instead of being made inactive")
 ap=int(e.state.units[0].ap);check(dispatch(e,a) and e.state.units[0].ap==ap-8 and e.state.units[0].entrenched and e.state.units[0].cell==[20,7],"defender actually fires from its retained fieldworks for the unchanged cost")
 e=small(["fr_10","qg_fr_Raoult"],[[18,6],[15,2]])
 view=observed(e);view.state.units[0].command_ok=false;view.state.units[0].supply_ok=false;view.state.units[0].isolation_turns=1;view.state.units[0].ap=8;view.state.units[0].turn_ap_limit=8;view.state.units[0].ammo_level=2
 before=view.duplicate(true);old=H91.new();old.profiles=profiles;old_action=old.choose(view);p=Planning.new(view.pack,view.state)
 check(old_action.kind=="move" and Guard.permits(p,0,old_action),"a known double cut can retreat rearwards without pretending both liaisons are already restored")
 a=fixed().choose(view)
 check(a.kind=="move" and p.path_cost(a.path,0)<=8 and view==before,"the actual guarded controller retains the affordable first-count fallback and its observation")
 e=small(["fr_15","fr_17","qg_fr_Raoult","pru_37","pru_38"],[[18,6],[15,5],[15,3],[19,5],[18,4]])
 e.pack.map.tiles[e.unit_cell(e.state.units[0])]="forest";old=H91.new();old.profiles=profiles;old_action=old.choose(observed(e))
 if old_action.kind=="fire":dispatch(e,old_action);old_action=old.choose(observed(e))
 view=observed(e);before=view.duplicate(true);p=Planning.new(view.pack,view.state);var defence=old.current_defence(p);var start=p.unit_cell(p.state.units[0]);var destination=int(old_action.path[-1])
 check(old_action.kind=="move" and defence.needs_withdrawal(p,0,start) and defence.needs_withdrawal(p,0,destination) and defence.encirclement_risk(p,0,destination)<defence.encirclement_risk(p,0,start),"an improving legal retreat may still have residual forecast pressure")
 a=fixed().choose(view)
 check(a.kind=="move" and a.get("v911_existing_withdrawal",false) and view==before and dispatch(e,a) and e.validate(e.state) and not e.state.units[0].encircled,"the guarded controller really executes that emergency escape instead of waiting for a perfect destination")
 e=ambush();e.state.ai_difficulty="medium";view=observed(e);var normal=load("res://war_engine/ai/v75_normal_ai.gd").new();normal.profiles=profiles
 check(fixed().choose(view)==normal.choose(view) and is_equal_approx(e.french_fire_received_factor(),.85),"Normal decisions and fifteen-percent protection remain frozen")
 e.state.ai_difficulty="hard";check(is_equal_approx(e.french_fire_received_factor(),.75),"Hard keeps twenty-five-percent protection")
 view=e.observation(0,[]);view.state.units=view.state.units.filter(func(u):return int(u.side)==0);view.pack.units=view.state.units.duplicate(true);before=view.duplicate(true);a=fixed().choose(view)
 check(a.kind not in ["fire","assault"] and view==before,"no hidden enemy or invented artillery target enters the safety forecast")
 print("V91.1 NIEDERWALD SORTIE SAFETY ",checks-failures,"/",checks);quit(1 if failures else 0)
