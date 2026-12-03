extends "res://tests/v43/test_v75.gd"
const Nieder=preload("res://war_engine/ai/french_niederwald.gd")
const Positions=preload("res://war_engine/ai/french_positions.gd")
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var e=small(["fr_14","fr_7","fr_9","qg_fr_Raoult","pru_37"],[[17,6],[11,5],[13,10],[15,4],[22,10]])
 var goal=e.index(Vector2i(18,6));e.pack.map.tiles[goal]="forest";var brain=bot();var view=observed(e);var before=view.duplicate(true);var action=brain.choose(view)
 print("NIED OCCUPY ",action)
 check(action.kind=="move" and action.unit=="fr_14" and int(action.path[-1])==goal,"assigned infantry occupies empty Niederwald before optional work")
 check(view==before and dispatch(e,action) and e.validate(e.state),"wood occupation uses native legal movement without mutating observation")
 check(e.state.units[0].cell==[18,6] and e.state.units[0].ap==8,"forest occupation pays two PA and retains the fortification budget")
 action=brain.choose(observed(e));check(action.kind=="entrench" and action.unit=="fr_14" and dispatch(e,action),"new woodland garrison really entrenches")
 check(e.state.units[0].entrenched and e.state.units[0].ap==0 and e.state.objective_owners.niederwald==0,"garrison protection and objective ownership remain native")
 check(e.state.units[1].cell==[11,5] and e.state.units[2].cell==[13,10],"Froeschwiller and Woerth garrisons are not stripped")
 # The actual scenario has a mounted token on the objective. Relief must use
 # two paid orders; there is never stacking, teleportation or a date change.
 e=small(["fr_14","fr_28","fr_7","fr_9","qg_fr_Raoult","qg_fr_Lartigue","pru_37"],[[17,6],[18,6],[11,5],[13,10],[15,4],[21,4],[24,10]])
 e.state.units[1].done=false;e.pack.map.tiles[goal]="forest";brain=bot();view=observed(e);before=view.duplicate(true);action=brain.choose(view);print("NIED RELIEF ",action)
 check(action.kind=="move" and action.unit=="fr_28" and view==before,"mounted garrison vacates only when infantry relief can actually arrive")
 var cost=e.path_cost(action.path,1)
 check(dispatch(e,action) and e.unit_at(goal)<0 and e.state.units[1].ap==16-cost,"cavalry relief pays its real cost and leaves the hex empty")
 action=brain.choose(observed(e));check(action.kind=="move" and action.unit=="fr_14" and dispatch(e,action),"infantry follows the cavalry relief with a second legal order")
 check(e.unit_at(goal)==0 and e.state.units[1].cell!=[18,6] and e.validate(e.state),"relieved objective has exactly one occupying unit")
 # One extra formation is kept in the covered sector, never all reserves.
 e=small(["fr_15","fr_14","fr_7","fr_9","qg_fr_Raoult","pru_37"],[[18,5],[18,6],[11,5],[13,10],[15,4],[21,8]])
 e.pack.map.tiles[e.unit_cell(e.state.units[0])]="forest";e.pack.map.tiles[goal]="forest"
 view=observed(e);var p=Planning.new(view.pack,view.state);var d=Defence.new();before=p.state.duplicate(true);d.prepare(p,Links.strict_networks(p,0))
 print("NIED SUPPORT ",d.nieder_support)
 check(d.nieder_support.size()==1 and d.nieder_support.has(0),"one free infantry formation supports the threatened wood")
 check(d.goal(0)==e.unit_cell(e.state.units[0]) and p.state==before,"already useful covered support is retained without free movement or live-state changes")
 check(d.garrisons.has(1) and d.garrisons.has(2) and d.garrisons.has(3),"all three primary garrisons retain their missions")
 # A supplied, strong woodland line does not flee from weak mounted raiders
 # merely because its HQ connection is cut. Double isolation still releases it.
 e=small(["fr_14","fr_15","qg_fr_Raoult","pru_54","pru_55"],[[18,6],[17,5],[15,4],[20,5],[18,8]])
 for n in [0,1]:e.state.units[n].entrenched=true;e.pack.map.tiles[e.unit_cell(e.state.units[n])]="forest"
 view=observed(e);view.state.units[0].command_ok=false;view.state.units[0].supply_ok=true;p=Planning.new(view.pack,view.state);d=Defence.new();d.prepare(p,Links.strict_networks(p,0))
 check(Nieder.holding_supported(p,d,0,p.unit_cell(p.state.units[0])) and not d.needs_withdrawal(p,0,p.unit_cell(p.state.units[0])),"supported woodland strength and two real exits justify holding after command-only loss")
 p.state.units[0].supply_ok=false;p.state.units[0].isolation_turns=1
 check(not Nieder.holding_supported(p,d,0,p.unit_cell(p.state.units[0])) and d.needs_withdrawal(p,0,p.unit_cell(p.state.units[0])),"no indefinite hold after double isolation")
 # Shared screen geometry must retain a cannon lane and every occupancy entry.
 e=small(["art_fr_Pellé0","fr_7","pru_37","qg_fr_Pellé"],[[10,5],[9,6],[10,9],[9,2]])
 view=observed(e);p=Planning.new(view.pack,view.state);var lanes=Positions.battery_lanes(p);before=p.state.duplicate(true);var cache=p.planning_occupants.duplicate(true)
 check(not Positions.retains_lanes(p,1,p.index(Vector2i(10,7)),lanes),"a new infantry screen cannot silence a currently clear battery")
 check(Positions.retains_lanes(p,1,p.index(Vector2i(9,7)),lanes) and p.state==before and p.planning_occupants==cache,"lateral screen preserves the cannon lane and restores all planning fields")
 # No relief into an overwhelming contact or a currently occupied infantry hex.
 e=small(["fr_14","fr_7","pru_36","pru_37","pru_38","qg_fr_Raoult"],[[17,6],[18,6],[19,6],[18,7],[19,5],[15,4]])
 view=observed(e);p=Planning.new(view.pack,view.state);d=Defence.new();d.prepare(p,Links.strict_networks(p,0));check(Nieder.occupy(p,d).is_empty(),"an existing infantry garrison is neither displaced nor stacked")
 print("V76 NIEDERWALD ",checks-failures,"/",checks);quit(1 if failures else 0)
