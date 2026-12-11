extends "res://tests/v43/test_v75.gd"
const Defence84=preload("res://war_engine/ai/french_defence_v84.gd")
const Positions84=preload("res://war_engine/ai/french_positions_v84.gd")
const Prior83=preload("res://war_engine/ai/french_hard_v83.gd")
const Reserves83=preload("res://war_engine/ai/french_reserves_v83.gd")
const Relief=preload("res://war_engine/ai/french_garrison_relief.gd")

func relief_case():
 var e=small(["fr_9","fr_10","fr_7","fr_14","qg_fr_Pellé","pru_36"],[[13,10],[12,9],[11,5],[18,6],[11,8],[13,12]])
 e.state.units[0].strength=1380;e.state.units[0].casualties=620;e.state.units[0].morale="shaken";e.state.units[0].cohesion=40;e.state.units[1].done=false;e.pack.map.tiles[e.index(Vector2i(13,10))]="village"
 return e

func old():
 var a=Prior83.new();a.profiles=profiles;return a

func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 # A real fresh regiment2000 cannot meet the old1.5x relief floor against
 # the shaken1380-man defender. Both moves must still be paid and legal.
 var e=relief_case();var view=observed(e);var p=Planning.new(view.pack,view.state);var d=Defence84.new();d.prepare(p,Links.strict_networks(p,0));var state=p.state.duplicate(true);var pack=p.pack.duplicate(true);var occupancy=p.planning_occupants.duplicate()
 var action=Positions84.relief(p,d)
 check(action.get("kind","")=="move" and action.unit=="fr_9","worn Wœrth defender receives a paid relief despite the historical1.5x size rejection")
 check(p.state==state and p.pack==pack and p.planning_occupants==occupancy,"hypothetical replacement restores strengths, occupancy, positions, pack and AP")
 check(old().choose(view).kind=="entrench","actual V83 comparison digs with the endangered defender")
 var brain=bot();var before=view.duplicate(true);action=brain.choose(view)
 check(action.kind=="move" and action.unit=="fr_9" and view==before,"V84 first moves the old defender without mutating its observation")
 var ap=int(e.state.units[0].ap);var cost=e.path_cost(action.path,0)
 check(dispatch(e,action) and e.state.units[0].ap==ap-cost and e.state.units[0].strength==1380 and e.validate(e.state),"old regiment really pays its escape and remains alive")
 action=brain.choose(observed(e));ap=int(e.state.units[1].ap);cost=e.path_cost(action.path,1)
 check(action.kind=="move" and action.unit=="fr_10" and int(action.path[-1])==e.index(Vector2i(13,10)),"fresh regiment completes the now-vacant Wœrth occupation")
 check(dispatch(e,action) and e.state.units[1].ap==ap-cost and e.state.units[1].strength==2000 and e.validate(e.state),"replacement pays normal movement and receives no strength or AP grant")
 check(e.state.units[2].cell==[11,5] and e.state.units[3].cell==[18,6],"relief strips neither other objective")
 e=relief_case();e.state.units[1].ap=2;view=observed(e);p=Planning.new(view.pack,view.state);d=Defence84.new();d.prepare(p,Links.strict_networks(p,0))
 check(Positions84.relief(p,d).is_empty(),"garrison is not removed for an unaffordable replacement")
 e=relief_case();e.state.units[1].cell=[11,5];e.state.units[2].cell=[10,5];view=observed(e);p=Planning.new(view.pack,view.state);d=Defence84.new();d.prepare(p,Links.strict_networks(p,0))
 check(Positions84.relief(p,d).is_empty(),"another held objective cannot supply the relief regiment")
 # Reinforcement before collapse: a useful current long-range shot must not
 # consume the reserve's entire activation when its garrison needs support.
 e=small(["fr_9","fr_10","fr_7","fr_14","qg_fr_Pellé","pru_36","art_pr_Sandrart0","art_pr_Schmidt0","pru_37"],[[13,10],[12,8],[11,5],[18,6],[11,6],[13,12],[14,13],[16,12],[14,10]])
 e.state.units[0].strength=1300;e.state.units[0].casualties=700;e.state.units[1].done=false;e.state.units[6].deployed=true;e.state.units[7].deployed=true
 e.pack.map.tiles[e.index(Vector2i(12,9))]="forest";e.pack.map.tiles[e.index(Vector2i(13,10))]="village"
 view=observed(e);before=view.duplicate(true);p=Planning.new(view.pack,view.state);d=Defence84.new();d.prepare(p,Links.strict_networks(p,0));state=p.state.duplicate(true);occupancy=p.planning_occupants.duplicate()
 check(e.fire_status(1,8)=="ok" and not Relief.exhausted(e,0),"reserve has a real current shot while Wœrth is not yet exhausted")
 action=Positions84.support(p,d)
 check(action.get("kind","")=="move" and action.unit=="fr_10" and p.state==state and p.planning_occupants==occupancy,"projected concentrated fire releases a spare before the garrison collapses")
 check(old().choose(view).kind=="entrench","actual V83 comparison spends this opportunity preparing the existing defender")
 action=bot().choose(view);ap=int(e.state.units[1].ap);cost=e.path_cost(action.path,1)
 check(action.kind=="move" and action.unit=="fr_10" and view==before and dispatch(e,action),"V84 really stages the supporting regiment by a legal paid move")
 check(e.state.units[1].ap==ap-cost and e.state.units[1].ap>=int(e.weapon(1).ap) and e.validate(e.state),"support retains one full native rifle salvo budget without extra AP")
 check(e.state.units[0].cell==[13,10] and e.state.units[2].cell==[11,5] and e.state.units[3].cell==[18,6],"support retains every existing objective defender")
 # Favorable paid counter protects a gun before optional evacuation.
 e=small(["fr_8","art_fr_Pellé0","fr_7","fr_9","fr_14","qg_fr_Pellé","pru_36"],[[13,9],[15,9],[11,5],[13,10],[18,6],[11,8],[14,10]])
 e.state.units[1].done=false;e.state.units[1].deployed=true;e.state.units[6].strength=500;e.state.units[6].casualties=e.state.units[6].initial_strength-500;e.state.units[6].morale="shaken"
 view=observed(e);before=view.duplicate(true)
 check(old().choose(view).kind=="limber","actual V83 comparison sends this battery away before the favorable counter")
 action=bot().choose(view)
 check(action.kind=="assault" and action.unit=="fr_8" and action.target=="pru_36" and view==before,"V84 promotes the existing favorable defensive counter before limbering")
 check(dispatch(e,action) and e.state.units[0].ap==4 and e.state.units[1].ap==16 and e.validate(e.state),"real counter pays three PA, preserving all gun PA and native reaction rules")
 # Projection cannot place an artillery battery beyond its infantry line.
 e=small(["art_fr_Pellé0","fr_7","qg_fr_Pellé","pru_36"],[[10,4],[9,2],[9,0],[10,10]])
 view=observed(e);p=Planning.new(view.pack,view.state);d=Defence84.new();d.prepare(p,Links.strict_networks(p,0));var prior=Defence.new();prior.prepare(p,Links.strict_networks(p,0));state=p.state.duplicate(true);occupancy=p.planning_occupants.duplicate();var dest=p.index(Vector2i(10,5))
 check(not prior.battery_exposed(p,0,dest) and d.battery_exposed(p,0,dest),"forward gun projection without an infantry screen is rejected before immediate assault range")
 check(p.state==state and p.planning_occupants==occupancy,"forward-screen forecast preserves all planning state and transit occupants")
 e.state.units[1].cell=[10,7];view=observed(e);p=Planning.new(view.pack,view.state);d=Defence84.new();d.prepare(p,Links.strict_networks(p,0))
 check(not d.battery_exposed(p,0,dest),"real infantry between the projected gun and observed enemy permits supported positioning")
 e=small(["art_fr_Pellé0","fr_7","pru_36","qg_fr_Pellé"],[[10,4],[11,5],[10,12],[9,2]]);e.state.units[0].deployed=true
 view=observed(e);before=view.duplicate(true);state=e.state.duplicate(true);var legacy_order=old().choose(view)
 p=Planning.new(view.pack,view.state);d=Defence84.new();d.prepare(p,Links.strict_networks(p,0))
 check(legacy_order.kind=="limber" and d.battery_exposed(p,0,int(legacy_order.path[-1])),"observed V83 fallback really proposes the unsupported forward gun route")
 action=bot().choose(view)
 check(action.kind=="end" and view==before and e.state==state,"final V84 order validation blocks the inherited fallback without altering real done/AP or observation fields")
 # Local second line must retain native links and a paid firing budget.
 e=small(["fr_15","fr_17","qg_fr_Raoult","pru_37","pru_38"],[[18,6],[15,5],[15,3],[19,5],[18,4]])
 for pos in [[18,6],[17,5],[16,5]]:e.pack.map.tiles[e.index(Vector2i(pos[0],pos[1]))]="forest"
 view=observed(e);p=Planning.new(view.pack,view.state);d=Defence84.new();d.prepare(p,Links.strict_networks(p,0));state=p.state.duplicate(true);occupancy=p.planning_occupants.duplicate();action=Positions84.fallback(p,d)
 check(action.get("kind","")=="move" and p.state==state and p.planning_occupants==occupancy,"real closing corridor gets a side-effect-free local second-line order")
 check(e.distance(int(action.path[-1]),e.index(Vector2i(18,6)))<=3 and e.pack.map.tiles[action.path[-1]]=="forest","selected retreat remains covered and near the defended objective")
 brain=bot();action=brain.choose(view)
 if action.kind=="fire":check(dispatch(e,action),"optional covering volley pays its complete native cost");action=brain.choose(observed(e))
 check(action.kind=="move" and action.unit=="fr_15" and dispatch(e,action) and e.validate(e.state),"same chosen local withdrawal is really executable after cover")
 var links=Links.strict_report(e,0,Links.strict_networks(e,0))
 check(links.supply_ok and not links.encircled,"local second line retains a real logistics route")
 e.end_side();e.end_side()
 for n in range(1,e.state.units.size()):
  if int(e.state.units[n].side)==0:e.state.units[n].done=true
 brain=bot();var fired_from_cover=false
 for step in range(6):
  action=brain.choose(observed(e))
  if action.kind=="end":break
  if action.kind=="fire" and action.unit=="fr_15":
   check(e.pack.map.tiles[e.unit_cell(e.state.units[0])]=="forest" and e.distance(e.unit_cell(e.state.units[0]),e.index(Vector2i(18,6)))<=3,"next activation really fires from the covered local second line")
   ap=int(e.state.units[0].ap);check(dispatch(e,action) and e.state.units[0].ap==ap-int(e.weapon(0).ap),"second-line volley pays its exact native rifle cost")
   fired_from_cover=true;break
  check(dispatch(e,action) and e.validate(e.state),"second-line preparation remains a native paid order")
 check(fired_from_cover,"local retreat yields an actual rifle contribution on the next activation")
 # A lost objective remains relevant for a safe paid approach/counter.
 e=small(["fr_8","fr_7","fr_14","qg_fr_Pellé","pru_37"],[[13,8],[11,5],[18,6],[11,6],[13,10]])
 e.state.objective_owners.elsasshausen=1;e.state.units[4].strength=500;e.state.units[4].casualties=e.state.units[4].initial_strength-500;e.state.units[4].morale="shaken";e.pack.map.tiles[e.index(Vector2i(13,10))]="village"
 view=observed(e);p=Planning.new(view.pack,view.state);d=Defence84.new();d.prepare(p,Links.strict_networks(p,0));var h=Prior83.new();h.profiles=profiles;h.settings=profiles.hard
 check(Reserves83.counter(p,d,h).is_empty() and not Positions84.counter(p,d,h).is_empty(),"recently lost strongpoint can receive a favorable approach rather than being excluded as unowned")
 brain=bot();action=brain.choose(view)
 check(action.kind=="move" and action.unit=="fr_8" and dispatch(e,action) and e.state.units[0].ap>=e.assault_cost(0),"objective approach really preserves the full native assault cost")
 action=brain.choose(observed(e));check(action.kind=="assault" and dispatch(e,action) and e.validate(e.state),"queued objective counter is revalidated and executed with normal melee and reactions")
 check(e.state.objective_owners.elsasshausen==0,"successful local counter really recaptures Wœrth")
 # Rules/mode metadata survive the saved game rather than a private AI goal.
 e=relief_case();e.state=JSON.parse_string(JSON.stringify(e.state));e.normalize();var store=Store.new("user://v84.json","v84");var restored=Rules.new(e.pack)
 check(store.save_game(e) and store.load_game(restored) and restored.state==e.state,"new defender state roundtrips without a schema change")
 check(bot().choose(observed(e))==bot().choose(observed(restored)),"same relief decision after save/load without an unsaved reservation")
 check(is_equal_approx(e.french_fire_received_factor(),0.80),"Difficile uses the explicitly requested20percent fire resistance")
 e.state.ai_difficulty="medium";check(is_equal_approx(e.french_fire_received_factor(),0.90),"Normal uses the explicitly requested10percent fire resistance")
 e=relief_case();action=bot().choose(observed(e));check(dispatch(e,action),"first relief move really executes before an interrupted saved session")
 e.state=JSON.parse_string(JSON.stringify(e.state));e.normalize();restored=Rules.new(e.pack)
 check(store.save_game(e) and store.load_game(restored) and restored.state==e.state,"half-completed relief is saved and reloaded exactly")
 action=bot().choose(observed(restored))
 check(action.kind=="move" and action.unit=="fr_10" and dispatch(restored,action) and restored.state.units[1].cell==[13,10],"new controller reconstructs and completes the replacement after reload")
 print("V84 DEFENCE AND RELIEF ",checks-failures,"/",checks);quit(1 if failures else 0)
