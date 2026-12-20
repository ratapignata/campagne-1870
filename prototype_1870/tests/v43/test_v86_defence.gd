extends "res://tests/v43/test_v85_defence.gd"
const T86=preload("res://war_engine/ai/french_tactics_v86.gd")
const Hard86=preload("res://war_engine/ai/french_hard_v86.gd")

func charge_case(approach: bool=false):
 var e=small(["fr_25","art_pr_Sandrart0","qg_fr_Raoult"],[[10 if approach else 11,4],[12,5],[10,1]])
 e.state.units[1].deployed=false
 return e

func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 # Four PA can pay digging and a real four-hex volley; next activation can
 # pay two volleys from the same prepared hex. Neither action is free.
 var e=small(["fr_9","pru_36","qg_fr_Pellé","fr_7","fr_10","fr_14"],[[10,3],[10,7],[9,0],[11,5],[13,10],[18,6]])
 e.pack.map.tiles[e.unit_cell(e.state.units[0])]="forest"
 var brain=bot();var view=observed(e);var original=view.duplicate(true);var action=brain.choose(view)
 check(action.kind=="entrench" and action.unit=="fr_9" and view==original,"covered long-range formation prepares without altering its observation")
 check(dispatch(e,action) and e.state.units[0].ap==8 and e.state.units[0].entrenched,"forest earthwork actually costs two PA")
 action=brain.choose(observed(e));check(action.kind=="fire" and action.unit=="fr_9" and dispatch(e,action),"dug formation really fires at four hexes in the same activation")
 check(e.state.units[0].ap==0 and e.state.events[-1].loss>0,"digging plus the salvo consume exactly four PA with native damage")
 e.end_side();e.end_side()
 for n in range(1,e.state.units.size()):
  if int(e.state.units[n].side)==0:e.state.units[n].done=true
 brain=bot()
 for k in range(2):
  action=brain.choose(observed(e));check(action.kind=="fire" and action.unit=="fr_9" and dispatch(e,action),"prepared infantry pays each of its two next-turn rifle volleys")
 check(e.state.units[0].entrenched and e.state.units[0].ap==0,"two salvos preserve the real earthwork")
 # With only one salvo left, digging must not consume it.
 e=small(["fr_9","pru_36","qg_fr_Pellé"],[[10,3],[10,7],[9,0]]);e.pack.map.tiles[e.unit_cell(e.state.units[0])]="village";e.state.units[0].ap=8
 var p=prepare85(e);check(T86.earthworks(p.e,p.d).is_empty(),"village digging cannot spend the sole remaining legal volley")
 action=bot().choose(observed(e));check(action.kind=="fire" and dispatch(e,action) and e.state.units[0].ap==0,"last two PA actually produce fire instead of optional digging")
 # A silent spare covers the major point before the real liaison is lost.
 e=small(["fr_8","fr_7","fr_9","fr_14","fr_10","qg_fr_Pellé","pru_36"],[[10,3],[11,5],[13,10],[18,6],[9,1],[9,0],[12,7]])
 for at in [[10,4],[10,5],[12,4]]:e.pack.map.tiles[e.index(Vector2i(at[0],at[1]))]="forest"
 p=prepare85(e);var saved_state=p.e.state.duplicate(true);var goals=p.d.goals.duplicate(true);var saved_occupancy=p.e.planning_occupants.duplicate()
 action=T86.major_support(p.e,p.d)
 check(action.get("kind","")=="move" and action.unit=="fr_8" and p.e.state==saved_state and p.d.goals==goals and p.e.planning_occupants==saved_occupancy,"major reserve forecast restores all state, goals and occupied hexes")
 view=observed(e);original=view.duplicate(true);action=bot().choose(view)
 check(action.kind=="move" and action.unit=="fr_8" and view==original and dispatch(e,action),"actual silent reserve moves to the threatened major point")
 check(e.state.units[0].ap>=int(e.weapon(0).ap) and e.validate(e.state),"major support move keeps a complete paid volley budget")
 check(e.state.units[1].cell==[11,5] and e.state.units[2].cell==[13,10] and e.state.units[3].cell==[18,6],"centre reinforcement strips none of the other occupied objectives")
 # Stable but heavily depleted local enemies may be countered using the
 # same existing native ratio and casualty bounds as other local counters.
 e=small(["fr_8","fr_7","fr_9","fr_14","qg_fr_Pellé","pru_36"],[[12,8],[11,5],[13,10],[18,6],[10,4],[12,9]])
 e.state.units[5].strength=400;e.state.units[5].casualties=e.state.units[5].initial_strength-400
 action=bot().choose(observed(e))
 check(action.kind=="assault" and action.unit=="fr_8" and dispatch(e,action),"favorable local counter occurs before optional rifle PA are spent")
 check(e.state.units[0].ap==4 and e.validate(e.state),"counter pays three PA and retains native losses, morale and reactions")
 # Visible limbered artillery is charged when the native odds, reaction,
 # landing liaison and escape forecasts permit it.
 e=charge_case();p=prepare85(e);var h=Hard86.new();h.profiles=profiles;h.settings=profiles.hard
 var state=p.e.state.duplicate(true);var occupancy=p.e.planning_occupants.duplicate();var pack=p.e.pack.duplicate(true)
 var forecast=T86.charge_forecast(p.e,p.d,h,0,1)
 check(forecast.allowed and p.e.state==state and p.e.planning_occupants==occupancy and p.e.pack==pack,"favorable gun charge forecast restores all positions, strength, pack and occupancy")
 view=observed(e);original=view.duplicate(true);action=bot().choose(view)
 check(action.kind=="assault" and action.unit=="fr_25" and action.target=="art_pr_Sandrart0" and view==original,"French Hard selects the observed gun opportunity")
 check(dispatch(e,action) and e.state.events[-1].kind=="charge" and e.state.units[0].ap==8 and e.validate(e.state),"actual cavalry charge costs two PA with native casualties and reaction")
 # The native double-cut ban still applies despite the same two-PA price.
 e=charge_case();e.state.units[0].command_ok=false;e.state.units[0].supply_ok=false;e.state.units[0].turn_ap_limit=8;e.state.units[0].ap=8;p=prepare85(e)
 check(not T86.charge_forecast(p.e,p.d,h,0,1).allowed,"two-PA double-cut cavalry cannot bypass its native charge ban")
 e=charge_case();e.state.units[0].ap=4;p=prepare85(e)
 check(T86.cavalry(p.e,p.d,h).is_empty(),"one remaining PA cannot finance a two-PA charge")
 # Pay the approach, save/reload its true state, then reconstruct the attack
 # without needing a new mandatory field in the save format.
 e=charge_case(true);brain=bot();action=brain.choose(observed(e));var ap=int(e.state.units[0].ap)
 check(action.kind=="move" and action.unit=="fr_25","nonadjacent gun receives a real affordable cavalry approach")
 if not action.has("path"):quit(1);return
 var cost=e.path_cost(action.path,0)
 check(dispatch(e,action) and e.state.units[0].ap==ap-cost and e.state.units[0].ap>=e.assault_cost(0),"paid approach reserves the complete native charge budget")
 e.state=JSON.parse_string(JSON.stringify(e.state));e.normalize();var store=Store.new("user://v86_charge.json","v86");var restored=Rules.new(e.pack)
 check(store.save_game(e) and store.load_game(restored) and restored.state==e.state,"cavalry approach survives an exact full-state roundtrip")
 action=bot().choose(observed(restored));ap=int(restored.state.units[0].ap)
 check(action.kind=="assault" and dispatch(restored,action) and restored.state.units[0].ap==ap-8,"reloaded controller revalidates and actually pays the charge")
 e=charge_case();view=e.observation(0,[]);original=view.duplicate(true);action=bot().choose(view)
 check(action.kind!="assault" and view==original,"unobserved artillery cannot create a charging target")
 # A real open river edge is still an illegal assault edge, never jumped.
 e=charge_case();e.state.units[0].ap=8;var start=e.unit_cell(e.state.units[0]);var target=e.unit_cell(e.state.units[1]);e.pack.map.river_edges.append({"a":start,"b":target,"bridge":false});e.river_links[e.river_key(start,target)]=false;p=prepare85(e)
 check(T86.cavalry(p.e,p.d,h).is_empty(),"river crossing plus charge cannot bypass terrain or AP restrictions")
 check(is_equal_approx(e.french_fire_received_factor(),0.75),"French AI Hard has the authorized twenty-five percent reduction")
 e.state.ai_difficulty="medium";check(is_equal_approx(e.french_fire_received_factor(),0.85),"French AI Normal has the authorized fifteen percent reduction")
 e.state.human_side=0;check(e.french_fire_received_factor()==1.0,"French player receives no AI protection")
 print("V86 PREPARED FIRE AND BATTERY CHARGES ",checks-failures,"/",checks);quit(1 if failures else 0)

# Historical policy reference; do not conflate this with the active V91 route.
func bot():
 var a=AI.new();a.profiles=profiles
 a.french_hard_brain=Hard86.new()
 a.french_hard_brain.profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles_v75.json"))
 return a
