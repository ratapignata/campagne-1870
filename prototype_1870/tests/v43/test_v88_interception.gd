extends "res://tests/v43/test_v88_defence.gd"

func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var e=small(["fr_25","art_pr_Schachtmeyer0","qg_fr_Raoult","fr_7","fr_9","fr_14"],[[8,3],[16,5],[10,1],[11,5],[13,10],[18,6]])
 e.state.units[1].deployed=false
 var p=prepare88(e);var action=Mounted88.stage(p.e,p.d)
 var budget=int(e.state.units[0].ap)
 check(action.get("kind","")=="move" and action.unit=="fr_25","interception begins with reserve prepositioning")
 if action.get("kind","")!="move":quit(1);return
 var cost=e.path_cost(action.path,0)
 check(dispatch(e,action) and e.state.units[0].ap==budget-cost,"reserve actually pays its prepositioning movement")
 check(e.state.units[0].command_ok and e.state.units[0].supply_ok and not e.state.units[0].encircled,"prepositioned cavalry keeps both real liaisons")
 # The marching battery remains still in this reproducible test; the next
 # turn is a legal opportunity, not a claim about a particular human order.
 e.end_side();e.end_side()
 for n in range(1,e.state.units.size()):
  if int(e.state.units[n].side)==0:e.state.units[n].done=true
 e.state=JSON.parse_string(JSON.stringify(e.state));e.normalize()
 var store=Store.new("user://v88_interception.json","v88-interception");var restored=Rules.new(e.pack)
 check(store.save_game(e) and store.load_game(restored) and e.state==restored.state,"prepositioned next-turn situation survives exact save/load")
 var brain=bot();var view=observed(restored);var before=view.duplicate(true);action=brain.choose(view);budget=int(restored.state.units[0].ap)
 check(action.kind=="move" and action.unit=="fr_25" and before==view,"fresh controller reconstructs the paid gun approach after loading")
 if action.kind!="move":quit(1);return
 cost=restored.path_cost(action.path,0)
 check(dispatch(restored,action) and restored.state.units[0].ap==budget-cost and restored.state.units[0].ap>=8,"approach reserves the real two-PA charge budget")
 action=brain.choose(observed(restored));budget=int(restored.state.units[0].ap)
 check(action.kind=="assault" and action.unit=="fr_25" and action.target=="art_pr_Schachtmeyer0","prepositioning leads to the observed moving-gun charge")
 check(dispatch(restored,action) and restored.state.events[-1].kind=="charge" and restored.state.units[0].ap==budget-8 and restored.validate(restored.state),"actual interception pays the unchanged charge cost and native combat rules")
 print("V88 STAGED GUN INTERCEPTION ",checks-failures,"/",checks);quit(1 if failures else 0)
