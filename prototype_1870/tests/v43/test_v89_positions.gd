extends "res://tests/v43/test_v88_defence.gd"
const H89=preload("res://war_engine/ai/french_hard_v89.gd")
const P89=preload("res://war_engine/ai/french_positions_v89.gd")

func plan89(e):
 var view=observed(e);var p=Planning.new(view.pack,view.state);var h=H89.new();h.profiles=profiles;h.settings=profiles.hard
 return {"e":p,"d":h.current_defence(p),"h":h}
func rear():
 var e=small(["fr_9","fr_8","fr_7","fr_10","fr_14","qg_fr_Pellé","pru_36"],[[4,10],[5,10],[11,5],[13,10],[18,6],[4,7],[27,17]])
 for n in [0,1]:e.pack.map.tiles[e.unit_cell(e.state.units[n])]="forest"
 e.refresh_support(false);e.refresh_intel();return e
func pincer():
 var e=small(["fr_15","qg_fr_Raoult","pru_37","pru_38","fr_7","fr_9","fr_14"],[[14,6],[11,3],[10,7],[12,5],[11,5],[13,10],[18,6]])
 e.pack.map.tiles[e.unit_cell(e.state.units[0])]="forest";e.state.units[0].entrenched=true;e.refresh_support(false);e.refresh_intel();return e
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var e=rear();var p=plan89(e);var original=p.e.state.duplicate(true);var occ=p.e.planning_occupants.duplicate();var old=prepare88(e)
 check(e.state.units[0].command_ok and e.state.units[0].supply_ok,"rear forest fixture has genuine native liaisons")
 check(not Fields87.holding_post(old.e,old.d,0) and P89.viable_post(p.e,p.d,0),"supported rear forest outside old objective and battery radii is now prepared")
 var previous_brain=H88.new();previous_brain.profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles_v75.json"))
 var previous_order=previous_brain.choose(observed(e))
 check(previous_order.kind=="move" and previous_order.unit=="fr_9","V88.1 comparison really leaves this supported rear wood instead of preparing it")
 var action=P89.prepare(p.e,p.d)
 check(action.get("kind","")=="entrench" and p.e.state==original and p.e.planning_occupants==occ,"preparation forecast restores all state and occupancy")
 var view=observed(e);original=view.duplicate(true);action=bot().choose(view)
 print("REAR ",JSON.stringify(action))
 check(view==original and action.kind=="entrench" and action.unit=="fr_9","full Hard controller prepares a supported rear position before optional travel")
 if action.kind!="entrench":quit(1);return
 check(dispatch(e,action) and e.state.units[0].ap==8 and e.state.units[0].entrenched and e.validate(e.state),"early preparation actually costs two PA")
 p=plan89(e);check(P89.holding(p.e,p.d,0),"paid supported forest post is retained")
 var state=p.e.state.duplicate(true)
 var offered=p.h.optional_order(p.e,p.d,func():return {"kind":"move","unit":"fr_9"} if p.e.can_act(0) else {})
 check(offered.is_empty() and p.e.state==state,"optional assignment cannot recruit the held regiment and restores flags")
 action=bot().choose(observed(e));print("HELD ",JSON.stringify(action))
 check(not (action.kind=="move" and action.get("unit","")=="fr_9"),"next real decision does not immediately abandon the paid earthwork")
 var store=Store.new("user://v89.json","v89");var loaded=Rules.new(e.pack)
 check(store.save_game(e) and store.load_game(loaded) and JSON.parse_string(JSON.stringify(e.state))==JSON.parse_string(JSON.stringify(loaded.state)),"native save schema keeps the complete prepared state")
 check(bot().choose(observed(e))==bot().choose(observed(loaded)),"same held-post decision after save/load")
 # Preparation and a paid four-hex volley fit the same native activation.
 e=rear();e.state.units[-1].cell=[4,14];e.refresh_support(false);e.refresh_intel();action=bot().choose(observed(e))
 print("DIG AND FIRE ",JSON.stringify(action))
 check(e.distance(e.unit_cell(e.state.units[0]),e.unit_cell(e.state.units[-1]))==4 and e.fire_status(0,e.state.units.size()-1)=="ok","native four-hex Chassepot shot exists")
 check(action.kind=="entrench" and dispatch(e,action) and e.state.units[0].ap==8,"preparation reserves the actual remaining volley budget")
 action=bot().choose(observed(e));check(action.kind=="fire" and action.unit=="fr_9" and dispatch(e,action) and e.state.units[0].ap==0 and e.state.units[0].entrenched,"native paid volley fires without leaving the fieldwork")
 e=rear();e.state.units[-1].cell=[4,14];e.state.units[0].ap=8;e.refresh_support(false);e.refresh_intel();action=bot().choose(observed(e))
 check(action.kind=="fire" and action.unit=="fr_9" and dispatch(e,action),"digging never consumes the only payable rifle salvo")
 # Existing two-salvo prepared infantry and the productive gun stay active.
 e=small(["fr_9","pru_36","qg_fr_Pellé"],[[10,3],[10,6],[9,1]]);e.state.units[0].entrenched=true
 for k in range(2):
  action=bot().choose(observed(e));check(action.kind=="fire" and dispatch(e,action),"holding does not disable either native rifle salvo")
 e=battery87();action=bot().choose(observed(e));check(action.kind=="fire" and action.unit=="art_fr_Pellé0" and dispatch(e,action),"productive artillery fires before optional preparation")
 e=pincer();p=plan89(e);old=prepare88(e)
 check(e.state.units[0].command_ok and e.state.units[0].supply_ok and not e.state.units[0].encircled,"observed pincer is detected before native liaisons are cut")
 check(not old.d.needs_withdrawal(old.e,0,old.e.unit_cell(old.e.state.units[0])) and p.d.alerts89.has(0),"two observed axes threaten the sourceward corridor earlier than V88.1")
 check(not P89.holding(p.e,p.d,0),"forecast pincer releases a paid earthwork for withdrawal")
 view=observed(e);original=view.duplicate(true);action=bot().choose(view);print("PREEMPTIVE ",JSON.stringify(action));var cost=e.path_cost(action.path,0) if action.kind=="move" else 0
 check(view==original and action.kind=="move" and action.unit=="fr_15" and action.get("v88_escape",false),"full Hard controller chooses the earlier real escape")
 check(dispatch(e,action) and e.state.units[0].ap==16-cost and not e.state.units[0].entrenched and e.validate(e.state),"earlier escape pays movement and loses the old fieldwork normally")
 check(e.state.units[0].command_ok and e.state.units[0].supply_ok,"earlier escape retains both real liaisons")
 # No omniscient flanking forecast, and no panic before a single opponent.
 e=pincer();view=e.observation(0,[]);view.state.units=view.state.units.filter(func(u):return int(u.side)==0);view.pack.units=view.state.units.duplicate(true)
 var pe=Planning.new(view.pack,view.state);var h=H89.new();h.profiles=profiles;h.settings=profiles.hard;var d=h.current_defence(pe)
 check(d.alerts89.is_empty(),"enemies absent from observation cannot close a projected corridor")
 e=pincer();e.state.units[2].strength=0;e.state.units[2].casualties=e.state.units[2].initial_strength;e.refresh_support(false);p=plan89(e)
 check(p.d.alerts89.is_empty(),"a lone visible opponent cannot trigger the new pincer warning")
 e=pincer();e.state.units[2].cell=[15,9];e.state.units[3].cell=[17,9];e.refresh_support(false);e.refresh_intel();p=plan89(e)
 check(p.d.alerts89.is_empty(),"two frontal opponents do not invent a sourceward flanking threat")
 e=rear();e.state.units[0].command_ok=false;p=plan89(e)
 check(not P89.viable_post(p.e,p.d,0),"command-only loss releases preparation and holding")
 e=rear();e.state.units[0].supply_ok=false;p=plan89(e)
 check(not P89.viable_post(p.e,p.d,0),"supply-only loss releases preparation and holding")
 e=rear();e.state.units[0].command_ok=false;e.state.units[0].supply_ok=false;p=plan89(e)
 check(not P89.viable_post(p.e,p.d,0) and P89.prepare(p.e,p.d).is_empty(),"cut infantry is not fixed in place by extra preparation")
 e=rear();e.state.ai_difficulty="medium";view=observed(e);var frozen=load("res://war_engine/ai/v75_normal_ai.gd").new();frozen.profiles=profiles
 check(bot().choose(view)==frozen.choose(view),"Normal still uses the frozen V75 policy")
 check(is_equal_approx(e.french_fire_received_factor(),.85),"Normal protection stays fifteen percent")
 e.state.ai_difficulty="hard";check(is_equal_approx(e.french_fire_received_factor(),.75),"Hard protection stays twenty-five percent")
 print("V89 PREPARED LINES AND EARLY WITHDRAWAL ",checks-failures,"/",checks);quit(1 if failures else 0)

# Historical policy reference; do not conflate this with the active V91 route.
func bot():
 var a=AI.new();a.profiles=profiles
 a.french_hard_brain=H89.new()
 a.french_hard_brain.profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles_v75.json"))
 return a
