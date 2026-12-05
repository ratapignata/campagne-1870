extends "res://tests/v43/test_v75.gd"
const Collective=preload("res://war_engine/ai/french_collective.gd")
const OldCounter=preload("res://war_engine/ai/french_counterattacks.gd")
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 # A visible mounted detachment causes a genuine command-only detour. Other
 # positions are declared synthetic, on plain terrain with native road costs.
 var e=small(["fr_8","fr_9","fr_7","fr_10","fr_14","qg_fr_Pellé","pru_54"],[[12,6],[12,15],[11,5],[13,10],[18,6],[12,2],[12,5]])
 e.state.units[0].ap=12
 var view=observed(e);var original=view.duplicate(true);var p=Planning.new(view.pack,view.state);var d=Defence.new();d.prepare(p,Links.strict_networks(p,0));var snapshot=p.state.duplicate(true);var cache=p.planning_occupants.duplicate(true)
 var targets=Collective.cutting_targets(p,d);var brain=bot();brain.settings=profiles.hard
 check(not e.state.units[0].command_ok and e.state.units[0].supply_ok and e.assault_status(0,6)=="ok","a command-only cut leaves the real three-PA assault legal")
 check(targets.has(6) and float(targets[6])>=float(e.state.units[0].strength),"visible raider removal demonstrably restores a native network")
 check(p.state==snapshot and p.planning_occupants==cache and view==original,"counterfactual removal restores strength, occupancy and observation exactly")
 check(OldCounter.choose(p,d,brain).is_empty(),"previous optional counterattack filter rejects this command-only cut")
 var action=Collective.counter(p,d,brain,targets)
 check(action.kind=="assault" and action.unit=="fr_8" and action.target=="pru_54","new controller selects a favourable native relief assault")
 check(dispatch(e,action) and e.state.units[0].ap==0 and e.validate(e.state),"relief assault pays all three remaining PA and resolves real losses and reaction")
 # Native double-cut restrictions remain authoritative even at two PA.
 p.state.units[0].command_ok=false;p.state.units[0].supply_ok=false;p.state.units[0].ap=8
 action=Collective.counter(p,d,brain,targets)
 check(action.is_empty() or action.kind=="fire" and p.fire_status(p.unit_index(action.unit),p.unit_index(action.target))=="ok","double-cut infantry cannot assault; an independently native-legal volley remains allowed")
 # A network cut whose hidden cause is not present cannot acquire a fictitious
 # rescue benefit. No actual hidden enemy is passed to the AI.
 e=small(["fr_8","fr_9","qg_fr_Pellé","pru_54"],[[10,6],[11,6],[10,2],[15,7]])
 view=observed(e);view.state.units[0].command_ok=false;p=Planning.new(view.pack,view.state);d=Defence.new();d.prepare(p,Links.strict_networks(p,0))
 check(d.origin_links[0].unknown_command and Collective.cutting_targets(p,d).is_empty(),"no imaginary restored link from an unknown cause behind fog")
 # Two formations have lost their real HQ through distance. The safe HQ must
 # rejoin them rather than gain arbitrary value by moving to the rear edge.
 e=small(["qg_fr_Pellé","fr_8","fr_9","pru_37"],[[10,1],[10,12],[11,12],[25,18]])
 view=observed(e);original=view.duplicate(true);var old=NormalV75.new();old.profiles=profiles;var baseline=old.choose(view);brain=bot();action=brain.choose(view)
 print("V78 HQ COVERAGE ",baseline," -> ",action)
 check(not e.state.units[1].command_ok and not e.state.units[2].command_ok,"both group formations are initially outside native command coverage")
 check(action.kind=="move" and action.unit=="qg_fr_Pellé" and view==original,"safe HQ repositions toward its own disconnected group without mutating input")
 var cost=e.path_cost(action.path,0)
 check(dispatch(e,action) and e.state.units[0].ap==16-cost and e.state.units[1].command_ok and e.state.units[2].command_ok,"paid HQ reposition actually reconnects both formations")
 check(e.validate(e.state),"collective reposition produces a semantically valid state")
 e.state=JSON.parse_string(JSON.stringify(e.state));e.normalize();var store=Store.new("user://v78_networks.json","v78");var loaded=Rules.new(e.pack)
 check(store.save_game(e) and store.load_game(loaded) and e.state==loaded.state,"all restored links and positions roundtrip through the unchanged save format")
 check(bot().choose(observed(e))==bot().choose(observed(loaded)),"same tactical decision after save and reload")
 # A still-intact three-PA gun reconnects before the double-cut cap arrives.
 e=small(["art_fr_Pellé0","fr_8","fr_7","qg_fr_Pellé","pru_37"],[[10,12],[11,13],[10,9],[10,1],[14,10]])
 e.state.units[0].deployed=true;e.state.units[0].ap=12
 view=observed(e);original=view.duplicate(true);brain=bot();action=brain.choose(view)
 print("V78 GUN RECONNECTION ",action)
 check(not e.state.units[0].command_ok and e.state.units[0].supply_ok and Collective.emergency(view),"gun and group have a real command-only interruption")
 check(action.kind=="limber" and action.unit=="art_fr_Pellé0" and view==original,"intact threatened gun reserves a paid route toward actual linked infantry")
 check(dispatch(e,action) and e.state.units[0].ap==8 and not e.state.units[0].deployed,"reconnection pays one PA for limbering")
 action=brain.choose(observed(e));var paid=e.path_cost(action.path,0) if action.kind=="move" else -1
 check(action.kind=="move" and action.unit=="art_fr_Pellé0" and dispatch(e,action),"revalidated battery continuation actually moves")
 check(e.state.units[0].ap==8-paid and e.state.units[0].command_ok and e.state.units[0].supply_ok and e.state.units[0].strength==250 and e.validate(e.state),"real paid retreat reconnects the intact250-man battery without bonus or teleportation")
 # Two disconnected spare formations can fall back toward a connected
 # second line without stripping any of the three actual objective garrisons.
 e=small(["fr_8","fr_9","fr_10","fr_7","fr_14","fr_15","qg_fr_Pellé","pru_37"],[[10,12],[11,13],[10,9],[11,5],[13,10],[18,6],[10,1],[25,18]])
 e.state.units[0].ap=12;view=observed(e);original=view.duplicate(true);action=bot().choose(view)
 check(not e.state.units[0].command_ok and not e.state.units[1].command_ok and e.state.units[2].command_ok,"regrouping starts from genuine own network reports")
 check(action.kind=="move" and action.unit=="fr_8" and view==original,"spare cut formation chooses a native route toward the linked second line")
 var spent=e.path_cost(action.path,0)
 check(spent<=4 and dispatch(e,action) and e.state.units[0].ap==12-spent and e.state.units[0].ap>=8,"short paid regroup retains a full two-PA rifle volley")
 check(e.state.units[0].command_ok and e.state.units[0].supply_ok and not e.state.units[0].encircled and e.validate(e.state),"regrouped formation actually restores both liaisons")
 check(e.state.units[3].cell==[11,5] and e.state.units[4].cell==[13,10] and e.state.units[5].cell==[18,6],"all three occupied objectives keep their original garrisons")
 print("V78 COLLECTIVE DEFENCE ",checks-failures,"/",checks);quit(1 if failures else 0)
