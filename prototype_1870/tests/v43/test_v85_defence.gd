extends "res://tests/v43/test_v84_defence.gd"
const D85=preload("res://war_engine/ai/french_defence_v85.gd")
const W85=preload("res://war_engine/ai/french_woerth_v85.gd")
const Old84=preload("res://war_engine/ai/french_hard_v84.gd")
const GunSafety=preload("res://war_engine/ai/french_battery_safety.gd")

func prepare85(e):
 var view=observed(e);var p=Planning.new(view.pack,view.state);var d=D85.new();d.prepare(p,Links.strict_networks(p,0));return {"e":p,"d":d}

func river_case():
 var e=small(["art_fr_Pellé0","fr_7","qg_fr_Pellé","pru_36","pru_37"],[[11,5],[9,4],[9,2],[11,7],[10,7]])
 e.state.units[0].deployed=true
 for col in range(e.width):
  var at=e.index(Vector2i(col,6))
  for next in e.neighbours(at):
   if e.cell(next).y!=7:continue
   e.pack.map.river_edges.append({"a":at,"b":next,"bridge":false});e.river_links[e.river_key(at,next)]=false
 return e

func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 # The last available 700-man infantry can hold an otherwise vacant town.
 var e=small(["fr_1","fr_7","fr_14","qg_fr_Ducrot","pru_36"],[[12,9],[11,5],[18,6],[11,8],[13,12]])
 var view=observed(e);var before=view.duplicate(true);var brain=bot();var action=brain.choose(view);var ap=int(e.state.units[0].ap)
 check(action.kind=="move" and action.unit=="fr_1" and int(action.path[-1])==e.index(Vector2i(13,10)),"vacant Wœrth accepts a legal 700-man garrison instead of a hard1000 floor")
 if not action.has("path"):printerr("Unexpected occupation order: ",action);quit(1);return
 var cost=e.path_cost(action.path,0)
 check(view==before and dispatch(e,action) and e.state.units[0].ap==ap-cost and e.validate(e.state),"occupation is paid and preserves the input observation")
 check(e.state.units[1].cell==[11,5] and e.state.units[2].cell==[18,6],"vacant Wœrth does not strip either other objective")
 # A generic fallback cannot quietly abandon a viable worn garrison.
 e=small(["fr_9","fr_7","fr_14","qg_fr_Pellé","pru_36"],[[13,10],[11,5],[18,6],[11,8],[13,12]])
 e.state.units[0].strength=918;e.state.units[0].casualties=1082;e.state.units[0].morale="shaken";e.state.units[0].cohesion=40;e.state.units[4].reactions=0
 var p=prepare85(e);var snapshot=p.e.state.duplicate(true);var occupancy=p.e.planning_occupants.duplicate()
 check(not W85.may_leave(p.e,p.d,{"kind":"move","unit":"fr_9","path":[313,312]}),"final fallback departure is refused when no replacement can really arrive")
 check(p.e.state==snapshot and p.e.planning_occupants==occupancy,"garrison guard restores strengths, positions and occupancy after forecasts")
 brain=bot();var ended=false
 for step in range(20):
  view=observed(e);before=view.duplicate(true);action=brain.choose(view)
  check(view==before and dispatch(e,action) and e.validate(e.state),"holding phase uses native legal orders without input mutations")
  check(e.state.units[0].cell==[13,10],"viable Wœrth garrison remains on the town throughout the phase")
  if action.kind=="end":ended=true;break
 check(ended,"holding the town does not create an infinite relief cycle")
 # An actual two-move relief is completed before unrelated fire can spend AP.
 e=relief_case();brain=bot();action=brain.choose(observed(e))
 check(action.kind=="move" and action.unit=="fr_9" and dispatch(e,action),"worn defender may leave when a fresh regiment can replace it")
 e.state=JSON.parse_string(JSON.stringify(e.state));e.normalize();var store=Store.new("user://v85_relief.json","v85");var restored=Rules.new(e.pack)
 check(store.save_game(e) and store.load_game(restored) and restored.state==e.state,"half-finished relief roundtrips without a new save schema")
 action=bot().choose(observed(restored));ap=int(restored.state.units[1].ap)
 check(action.kind=="move" and action.unit=="fr_10" and int(action.path[-1])==313,"new controller completes vacant-town occupation immediately after reload")
 cost=restored.path_cost(action.path,1)
 check(dispatch(restored,action) and restored.state.units[1].ap==ap-cost and restored.unit_at(313)==1 and restored.validate(restored.state),"replacement really reaches Wœrth and pays its exact movement cost")
 # A gun across an open river can shoot despite an enemy rifle in range.
 e=river_case();p=prepare85(e);var prior=Defence84.new();prior.prepare(p.e,Links.strict_networks(p.e,0));snapshot=p.e.state.duplicate(true)
 check(e.fire_status(0,3)=="ok" and not GunSafety.assault_exposed(p.e,p.d,0,e.unit_cell(e.state.units[0])),"river blocks the native assault approach but preserves a legal cannon target")
 check(prior.battery_exposed(p.e,0,e.unit_cell(e.state.units[0])) and not p.d.battery_exposed(p.e,0,e.unit_cell(e.state.units[0])),"limited rifle pressure does not automatically evacuate the viable firing battery")
 check(p.e.state==snapshot,"gun threat forecast restores every planning field")
 view=observed(e);before=view.duplicate(true);action=bot().choose(view)
 check(action.kind=="fire" and action.unit=="art_fr_Pellé0" and dispatch(e,action),"battery actually fires before optional displacement")
 check(view==before and e.state.units[0].ap==4 and e.state.events[-1].loss>0,"additional cannon volley costs three PA with native damage and reaction")
 # Deployment and firing exactly fit an intact four-PA activation.
 e=small(["art_fr_Pellé0","fr_7","pru_36","qg_fr_Pellé"],[[20,1],[19,3],[20,5],[19,0]])
 brain=bot();action=brain.choose(observed(e));check(action.kind=="deploy" and dispatch(e,action) and e.state.units[0].ap==12,"limbered supported gun pays one PA to deploy")
 action=brain.choose(observed(e));check(action.kind=="fire" and dispatch(e,action) and e.state.units[0].ap==0,"deployed gun really spends the other three PA firing in this activation")
 # A fourth-band volley must precede an unrelated silent gun's staging move.
 e=small(["fr_9","art_fr_Pellé0","pru_36","qg_fr_Pellé"],[[10,3],[20,8],[10,7],[9,0]])
 e.state.units[1].done=false;brain=bot();var gun_ap=int(e.state.units[1].ap)
 for step in range(2):
  view=observed(e);before=view.duplicate(true);action=brain.choose(view)
  check(action.kind=="fire" and action.unit=="fr_9" and dispatch(e,action),"each available fourth-band rifle volley is actually executed before optional gun travel")
  check(view==before and e.state.events[-1].loss>0 and e.validate(e.state),"fourth-band fire uses the unmodified native range and damage")
 check(e.state.units[0].ap==0 and e.state.units[1].ap==gun_ap,"two infantry salvos consume four PA without borrowing gun AP")
 # A narrowing forest corridor is handled before the current links fail.
 e=small(["fr_15","fr_17","fr_7","qg_fr_Raoult","pru_37","pru_38"],[[18,6],[19,5],[15,3],[15,2],[18,3],[20,5]])
 e.state.units[1].done=false;e.pack.map.tiles[e.unit_cell(e.state.units[1])]="forest";p=prepare85(e)
 check(e.state.units[1].supply_ok and p.d.early_corridors.has(1),"observed flank pressure releases an endangered formation before supply is actually cut")
 brain=bot();action=brain.choose(observed(e))
 if action.kind=="fire":check(dispatch(e,action),"covering volley is paid before the still-affordable escape");action=brain.choose(observed(e))
 check(action.kind=="move" and action.unit=="fr_17" and dispatch(e,action) and e.validate(e.state),"early corridor warning produces a real paid retreat")
 var links=Links.strict_report(e,1,Links.strict_networks(e,0));check(links.supply_ok and not links.encircled,"retreated wood formation retains a native viable supply route")
 e.state.units[0].encircled=true;p=prepare85(e)
 check(W85.escape_required(p.e,p.d,0),"occupation preference never prohibits escape from actual reported enclosure")
 check(is_equal_approx(e.french_fire_received_factor(),0.75),"Hard resistance remains twenty-five percent")
 e.state.ai_difficulty="medium";check(is_equal_approx(e.french_fire_received_factor(),0.85),"Normal resistance remains fifteen percent")
 print("V85 GARRISON FIRE AND CORRIDORS ",checks-failures,"/",checks);quit(1 if failures else 0)

func bot():
 var a=AI.new();a.profiles=profiles;return a
