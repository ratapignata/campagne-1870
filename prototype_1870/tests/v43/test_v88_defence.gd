extends "res://tests/v43/test_v87_defence.gd"
const H88=preload("res://war_engine/ai/french_hard_v88.gd")
const D88=preload("res://war_engine/ai/french_defence_v88.gd")
const C88=preload("res://war_engine/ai/french_corridors_v88.gd")
const P88=preload("res://war_engine/ai/french_posts_v88.gd")
const Mounted88=preload("res://war_engine/ai/french_cavalry_v88.gd")

func prepare88(e):
 var view=observed(e);var p=Planning.new(view.pack,view.state);var h=H88.new();h.profiles=profiles;h.settings=profiles.hard
 return {"e":p,"d":h.current_defence(p)}

func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var e=small(["fr_9","pru_36","qg_fr_Pellé"],[[10,3],[10,7],[9,0]])
 var view=observed(e);var before=view.duplicate(true);var p=Planning.new(view.pack,view.state);var saved=p.state.duplicate(true);var occ=p.planning_occupants.duplicate();var d=D88.new();d.prepare(p,Links.strict_networks(p,0))
 check(view==before and p.state==saved and p.planning_occupants==occ,"full-budget forecasts restore all public fields and occupancy")
 var foe=p.unit_index("pru_36");var maximum=0
 for at in d.mobility88.get(foe,{}):maximum=maxi(maximum,p.distance(p.unit_cell(p.state.units[foe]),at))
 check(maximum>=3,"pincer forecast uses four native PA instead of one UI-number PA")
 check(d.alerts88.is_empty(),"one frontal opponent does not evacuate the line")
 e.state.units[0].entrenched=true;var brain=bot()
 for k in range(2):
  var a=brain.choose(observed(e));check(a.kind=="fire" and a.unit=="fr_9" and dispatch(e,a),"prepared infantry really fires both paid salvos")
 check(e.state.units[0].ap==0 and e.state.units[0].entrenched,"rifle volleys retain paid fieldworks")
 # Forest preparation and native 4-hex fire remain compatible.
 e=small(["fr_9","pru_36","qg_fr_Pellé","fr_7","fr_10","fr_14"],[[10,3],[10,7],[9,0],[11,5],[13,10],[18,6]])
 e.pack.map.tiles[e.unit_cell(e.state.units[0])]="forest";brain=bot();var a=brain.choose(observed(e))
 check(a.kind=="entrench" and dispatch(e,a) and e.state.units[0].ap==8,"covered rifle post pays two PA for preparation")
 a=brain.choose(observed(e));check(a.kind=="fire" and dispatch(e,a) and e.state.units[0].ap==0,"forest post still pays its four-hex volley")
 # A real Wœrth garrison digs before optional moves, with its own paid budget.
 e=small(["fr_9","fr_7","fr_14","qg_fr_Pellé","pru_36"],[[13,10],[11,5],[18,6],[11,8],[25,18]])
 p=prepare88(e);a=P88.fortify(p.e,p.d)
 check(a.get("kind","")=="entrench" and a.unit=="fr_9" and dispatch(e,a),"Wœrth garrison really entrenches")
 check(e.state.units[0].cell==[13,10] and e.state.units[0].entrenched and e.state.units[0].ap==8,"Wœrth preparation preserves the town and pays two PA")
 # Staged extraction can progress at unchanged immediate isolation risk.
 e=small(["fr_15","fr_17","qg_fr_Raoult","pru_37","pru_38"],[[24,2],[10,4],[9,0],[18,5],[19,4]])
 e.state.units[0].command_ok=false;e.state.units[0].supply_ok=false;e.state.units[0].isolation_turns=1;e.state.units[0].turn_ap_limit=8;e.state.units[0].ap=8
 p=prepare88(e);saved=p.e.state.duplicate(true);occ=p.e.planning_occupants.duplicate();a=C88.escape(p.e,p.d)
 check(p.d.alerts88.has(0) and a.get("kind","")=="move" and a.unit=="fr_15","double-cut infantry gets a paid multi-step source route")
 check(p.e.state==saved and p.e.planning_occupants==occ,"escape calculation changes no real or planning state")
 if a.has("path"):
  var field=C88.route_field(p.e,p.d,0);check(int(field[int(a.path[-1])])<int(field[int(a.path[0])]),"partial escape advances toward the real supply source")
  var cost=e.path_cost(a.path,0);check(dispatch(e,a) and e.state.units[0].ap==8-cost and e.validate(e.state),"partial escape pays native AP and preserves valid state")
 # Real gun safety, historical attrition and existing paid charge safeguards.
 e=battery87();a=bot().choose(observed(e));check(a.kind=="fire" and a.unit=="art_fr_Pellé0" and dispatch(e,a),"productive safe battery fires before optional reposition")
 check(e.state.units[0].ap==4 and e.state.events[-1].cannon,"cannon salvo costs the unchanged three PA")
 e=charge_case(true);brain=bot();a=brain.choose(observed(e));check(a.kind=="move" and dispatch(e,a),"mounted gun interception pays its real approach")
 a=brain.choose(observed(e));check(a.kind=="assault" and dispatch(e,a) and e.state.events[-1].kind=="charge","paid approach continues as an actual two-PA charge")
 e=charge_case();e.state.units[0].command_ok=false;e.state.units[0].supply_ok=false;p=prepare88(e)
 check(not T86.charge_forecast(p.e,p.d,H88.new(),0,1).allowed,"double-cut cavalry still cannot charge")
 # A mounted reserve moves toward an observed marching battery while safe.
 e=small(["fr_25","art_pr_Sandrart0","qg_fr_Raoult","fr_7","fr_9","fr_14"],[[8,3],[16,5],[10,1],[11,5],[13,10],[18,6]])
 e.state.units[1].deployed=false;p=prepare88(e);saved=p.e.state.duplicate(true);occ=p.e.planning_occupants.duplicate();a=Mounted88.stage(p.e,p.d)
 check(a.get("kind","")=="move" and a.unit=="fr_25","reserve stages toward observed limbered guns")
 check(p.e.state==saved and p.e.planning_occupants==occ,"mounted staging forecasts restore all planning fields")
 if a.has("path"):
  var cost=e.path_cost(a.path,0);check(dispatch(e,a) and e.state.units[0].ap==16-cost,"mounted reserve pays movement without a free charge move")
 e.state.turn=12;p=prepare88(e);check(C88.regroup(p.e,p.d).is_empty(),"regrouping doctrine is not enabled before turn thirteen")
 # A real current cut can require more than this activation to reconnect.
 e=small(["fr_15","fr_17","qg_fr_Raoult","pru_36","pru_37","pru_38","pru_39","pru_40"],[[24,2],[10,4],[9,0],[19,0],[19,2],[19,4],[19,6],[19,8]])
 e.state.units[0].turn_ap_limit=8;e.state.units[0].ap=8;e.state.units[0].isolation_turns=1
 check(not e.state.units[0].command_ok and not e.state.units[0].supply_ok,"native enemy positions really cut both liaisons before extraction")
 p=prepare88(e);a=C88.escape(p.e,p.d)
 check(a.get("kind","")=="move" and a.unit=="fr_15" and dispatch(e,a),"actual double-cut formation executes a staged escape")
 check(not e.state.units[0].command_ok and not e.state.units[0].supply_ok and e.state.units[0].ap==4,"paid partial route need not magically restore a liaison in one step")
 # A useful wood post can be occupied and prepared in the same real turn.
 e=small(["fr_15","fr_17","qg_fr_Raoult","pru_36","fr_7","fr_9"],[[16,8],[18,6],[15,4],[25,18],[11,5],[13,10]])
 for c in [[17,7],[18,7],[18,8]]:e.pack.map.tiles[e.index(Vector2i(c[0],c[1]))]="forest"
 p=prepare88(e);a=P88.woods(p.e,p.d)
 check(a.get("kind","")=="move" and dispatch(e,a) and e.state.units[0].ap==8,"forest screen uses a native two-PA approach")
 p=prepare88(e);a=P88.fortify(p.e,p.d)
 check(a.get("kind","")=="entrench" and dispatch(e,a) and e.state.units[0].ap==0 and e.state.units[0].entrenched,"arrived forest screen really prepares its new post")
 # Very worn survivors also get the rear regrouping route, not just the
 # >=35% strength formations eligible to act as infantry screens.
 e=small(["fr_9","qg_fr_Pellé","pru_36"],[[10,3],[9,0],[25,18]])
 e.state.units[0].strength=500;e.state.units[0].casualties=1500;e.state.turn=12;p=prepare88(e)
 check(C88.regroup(p.e,p.d).is_empty(),"depleted survivor does not regroup one turn too early")
 e.state.turn=13;p=prepare88(e);a=C88.regroup(p.e,p.d)
 check(a.get("kind","")=="move" and a.unit=="fr_9" and dispatch(e,a),"turn-thirteen regrouping really moves a badly depleted survivor")
 check(e.distance(e.unit_cell(e.state.units[0]),e.index(Vector2i(5,0)))<=3 and e.state.units[0].cell!=[5,0] and e.state.units[0].supply_ok,"regrouping uses paid nearby cells without occupying or replacing the supply source")
 # Headquarters follow separated members while staying outside assault.
 e=small(["qg_fr_Pellé","fr_9","fr_10","pru_36"],[[8,0],[20,3],[20,4],[25,18]])
 check(not e.state.units[1].command_ok and not e.state.units[2].command_ok,"group really starts outside its native command radius")
 p=prepare88(e);a=C88.headquarters(p.e,p.d)
 check(a.get("kind","")=="move" and a.unit=="qg_fr_Pellé" and dispatch(e,a),"headquarters pays a safe group-support relocation")
 check(e.state.units[1].command_ok and e.state.units[2].command_ok and e.validate(e.state),"headquarters relocation restores both native command reports")
 e=battery87();e.state=JSON.parse_string(JSON.stringify(e.state));e.normalize();var store=Store.new("user://v88.json","v88");var loaded=Rules.new(e.pack)
 check(store.save_game(e) and store.load_game(loaded) and e.state==loaded.state,"V88 full save roundtrip keeps the existing schema")
 check(bot().choose(observed(e))==bot().choose(observed(loaded)),"new tactical decisions reconstruct deterministically after load")
 view=e.observation(0,[]);before=view.duplicate(true);a=bot().choose(view)
 check(a.kind!="fire" and before==view,"hidden targets never become gun or interception orders")
 check(is_equal_approx(e.french_fire_received_factor(),0.75),"Hard protection unchanged at twenty-five percent")
 e.state.ai_difficulty="medium";check(is_equal_approx(e.french_fire_received_factor(),0.85),"Normal protection unchanged at fifteen percent")
 print("V88 CORRIDORS POSTS AND MOUNTED RESERVE ",checks-failures,"/",checks);quit(1 if failures else 0)

# Historical policy reference; do not conflate this with the active V91 route.
func bot():
 var a=AI.new();a.profiles=profiles
 a.french_hard_brain=H88.new()
 a.french_hard_brain.profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles_v75.json"))
 return a
