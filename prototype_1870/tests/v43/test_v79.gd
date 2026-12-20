extends "res://tests/v43/test_v75.gd"
const Plan79=preload("res://war_engine/ai/french_plan_v79.gd")
const Hard78=preload("res://war_engine/ai/french_hard_v78.gd")
func planning(e) -> Array:
 var v=observed(e);var p=Planning.new(v.pack,v.state);var d=Defence.new();d.prepare(p,Links.strict_networks(p,0));Plan79.prepare(p,d);return [p,d]
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 # A connected regiment in the open has a profitable legal volley. The V75
 # prepared-volley gate rejects it solely because it is not already dug in.
 var e=small(["fr_9","pru_36","qg_fr_Pellé"],[[10,3],[10,6],[9,1]])
 var pd=planning(e);var p=pd[0];var d=pd[1];var state=p.state.duplicate(true);var pack=p.pack.duplicate(true);var occupancy=p.planning_occupants.duplicate(true)
 check(Prepared.rifle_volley(p,d,profiles.hard).is_empty() and Plan79.volley(p,d,profiles.hard).kind=="fire","productive open-field volley no longer waits for optional movement")
 check(p.state==state and p.pack==pack and p.planning_occupants==occupancy,"all forecast fields, weapon variance and occupancy restored")
 var brain=bot();var before=observed(e);var original=before.duplicate(true)
 for k in range(2):
  var action=brain.choose(observed(e));check(action.kind=="fire" and action.unit=="fr_9" and dispatch(e,action),"each native two-PA volley is actually executed")
 check(e.state.units[0].ap==0 and e.state.shots==2 and e.validate(e.state),"two volleys cost four PA, with real ammunition, casualties and reactions")
 check(before==original,"caller observation remains unchanged")
 # Depletion keeps its native penalty, but a useful three-hex volley must
 # not be suppressed by an extra AI-only ammunition recovery preference.
 e=small(["fr_9","pru_36","qg_fr_Pellé"],[[10,3],[10,6],[9,1]])
 e.state.units[0].ammo_level=2;brain=bot()
 for k in range(2):
  var shot=brain.choose(observed(e));check(shot.kind=="fire" and dispatch(e,shot),"productive depleted-ammunition infantry volley precedes optional recovery")
 check(e.state.units[0].ap==0 and e.state.units[0].ammo_level==2 and is_equal_approx(e.ammo_factor(0),0.65),"extra real firing retains the native depletion penalty and pays all PA")
 # A covered reserve with only two PA left retains its last legal volley.
 e=small(["fr_9","pru_36","qg_fr_Pellé"],[[10,3],[10,6],[9,1]])
 e.pack.map.tiles[e.unit_cell(e.state.units[0])]="village";e.state.units[0].ap=8
 var action=bot().choose(observed(e))
 check(action.kind=="fire" and dispatch(e,action) and e.state.units[0].ap==0,"covered reserve uses its final legal volley before optional entrenchment")
 # V86 explicitly prepares a covered position when digging and one volley
 # are both payable; prepared-position two-volley coverage remains above.
 e=small(["fr_9","pru_36","qg_fr_Pellé"],[[10,3],[10,6],[9,1]])
 e.pack.map.tiles[e.unit_cell(e.state.units[0])]="forest";brain=bot();action=brain.choose(observed(e))
 var prepared_first=action.kind=="entrench"
 check(action.kind in ["fire","entrench"] and dispatch(e,action) and e.state.units[0].ap==8 and bool(e.state.units[0].entrenched)==prepared_first,"V85 volley or covered preparation pays its real two PA")
 action=brain.choose(observed(e));check(action.kind=="fire" and dispatch(e,action) and e.state.units[0].ap==0 and bool(e.state.units[0].entrenched)==prepared_first,"second native volley is paid with no free fieldworks")
 # Proactive HQ shelter is lateral, supplied and escorted rather than row0.
 e=small(["qg_fr_Pellé","fr_8","fr_9","pru_37"],[[10,1],[9,3],[11,3],[10,4]])
 pd=planning(e);p=pd[0];d=pd[1];state=p.state.duplicate(true);occupancy=p.planning_occupants.duplicate(true);action=Plan79.headquarters(p,d)
 check(action.kind=="move" and action.unit=="qg_fr_Pellé" and p.state==state and p.planning_occupants==occupancy,"HQ route forecast restores input including friendly transit occupants")
 var spent=e.path_cost(action.path,0);check(dispatch(e,action) and e.state.units[0].ap==16-spent and e.state.units[0].cell[1]>=2,"HQ takes a paid lateral route away from the exposed rear edge")
 var links=Links.strict_report(e,0,Links.strict_networks(e,0));check(links.supply_ok and not links.encircled and e.validate(e.state),"HQ shelter remains supplied and semantically valid")
 # Threatened full-crew guns must reserve their limber/movement budget before
 # firing: the cavalry approach is legal under the unmodified native rules.
 e=small(["art_fr_Pellé0","fr_8","qg_fr_Pellé","pru_54"],[[10,5],[8,4],[8,1],[10,9]])
 e.state.units[0].deployed=true;brain=bot();original=observed(e);before=original.duplicate(true);action=brain.choose(original)
 check(action.kind=="limber" and action.unit=="art_fr_Pellé0" and dispatch(e,action) and e.state.units[0].ap==12,"healthy exposed battery pays limbering before using its three-PA shot")
 check(before==original,"gun safety planning preserves the supplied observation")
 action=brain.choose(observed(e));spent=e.path_cost(action.path,0) if action.kind=="move" else 0
 check(action.kind=="move" and action.unit=="art_fr_Pellé0" and dispatch(e,action) and e.state.units[0].ap==12-spent,"battery relocation is revalidated and pays its actual route")
 check(e.state.units[0].strength==250 and e.validate(e.state),"battery safety gives no extra crews or rule bonus")
 # Healthy reserves reach Wœrth without stripping either other objective.
 e=small(["fr_9","fr_7","fr_14","qg_fr_Pellé","pru_37"],[[12,9],[11,5],[18,6],[12,6],[13,13]])
 pd=planning(e);p=pd[0];d=pd[1];state=p.state.duplicate(true);occupancy=p.planning_occupants.duplicate(true);action=Plan79.woerth(p,d)
 check(action.kind=="move" and action.unit=="fr_9" and p.state==state and p.planning_occupants==occupancy,"strong connected reserve is selected for vacant Wœrth without mutating planning state")
 check(dispatch(e,action) and e.state.units[0].cell==[13,10] and e.state.units[0].ap>=int(e.pack.rules.entrenchment.ap),"native occupation reaches the actual two-star village and retains digging budget")
 check(e.state.units[1].cell==[11,5] and e.state.units[2].cell==[18,6] and e.validate(e.state),"Frœschwiller and Niederwald keep their original garrisons")
 # A first liaison break is not necessary to recognize a visible rear threat.
 e=small(["fr_15","fr_17","fr_7","qg_fr_Raoult","pru_37","pru_38"],[[18,6],[19,5],[15,3],[15,2],[18,3],[20,5]])
 pd=planning(e);p=pd[0];d=pd[1]
 check(d.corridor_alerts.has(1) and not d.corridor_alerts.has(0),"observed rear pressure releases the spare formation but preserves the occupied objective")
 # An exposed opponent on the lost two-star objective remains a real
 # immediate counterattack opportunity, before the new firing priority.
 e=small(["fr_9","pru_36","qg_fr_Pellé"],[[13,9],[13,10],[12,6]])
 e.state.objective_owners.elsasshausen=1;e.state.units[1].strength=350;e.state.units[1].casualties=e.state.units[1].initial_strength-350
 action=bot().choose(observed(e))
 check(action.kind=="assault" and dispatch(e,action) and e.state.objective_owners.elsasshausen==0,"profitable native objective recapture still precedes optional rifle fire")
 # Save/load and fog checks use real native state, not a fictional UI label.
 e.state=JSON.parse_string(JSON.stringify(e.state));e.normalize();var store=Store.new("user://v79.json","v79");var loaded=Rules.new(e.pack)
 check(store.save_game(e) and store.load_game(loaded) and e.state==loaded.state,"all native states survive exact save/load with no format change")
 check(bot().choose(observed(e))==bot().choose(observed(loaded)),"same decision after save/load")
 var world=Rules.new(data);world.new_game(1,"hard");var twin=Rules.new(data,world.state.duplicate(true));twin.normalize();twin.state.units[twin.unit_index("pru_55")].cell=[29,19];world.refresh_intel();twin.refresh_intel()
 check(world.observation(0)==twin.observation(0) and bot().choose(world.observation(0))==bot().choose(twin.observation(0)),"hidden enemy locations cannot affect Hard decisions")
 print("V79 FRENCH FIRE AND SURVIVAL ",checks-failures,"/",checks);quit(1 if failures else 0)
