extends "res://tests/v43/test_v75.gd"
const Previous75=preload("res://tests/reference_v75/tactical_ai.gd")
const Counter=preload("res://war_engine/ai/french_counterattacks.gd")
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var e=small(["fr_8","art_fr_Pellé0","fr_7","fr_9","fr_14","qg_fr_Pellé","pru_54","pru_37"],[[12,5],[12,6],[11,5],[13,10],[18,6],[11,3],[13,5],[12,11]])
 e.state.units[1].done=false;e.state.units[1].deployed=true;var brain=bot();var view=observed(e);var before=view.duplicate(true);var old=Previous75.new();old.profiles=profiles;var baseline=old.choose(view);var action=brain.choose(view)
 print("COUNTER SCREEN ",baseline," -> ",action)
 check(action.kind=="assault" and action.unit=="fr_8" and action.target=="pru_54","ready spare infantry counterattacks the mounted threat to its battery")
 check(view==before and dispatch(e,action) and e.validate(e.state),"counterattack uses actual native assault and reaction resolution")
 check(e.state.units[0].ap==4 and e.state.units[1].ap==16,"infantry pays three PA without consuming or granting any cannon PA")
 check(e.state.units[2].cell==[11,5] and e.state.units[3].cell==[13,10] and e.state.units[4].cell==[18,6],"local counterattack retains all three objective garrisons")
 action=brain.choose(observed(e));check(action.kind=="fire" and action.unit=="art_fr_Pellé0" and dispatch(e,action),"protected battery contributes an actual cannon shot after the counterattack")
 check(e.state.units[1].ap==4 and e.state.events[-1].cannon,"cannon pays its unchanged three PA firing cost")
 # Native road approach is one PA, leaving exactly three PA for the assault.
 e=small(["fr_8","art_fr_Pellé0","fr_7","fr_9","fr_14","qg_fr_Pellé","pru_54"],[[13,11],[15,9],[11,5],[13,10],[18,6],[11,11],[14,9]])
 e.state.units[1].done=false;e.state.units[1].deployed=true;brain=bot();view=observed(e);before=view.duplicate(true);action=brain.choose(view);print("COUNTER APPROACH ",action)
 check(action.kind=="move" and action.unit=="fr_8" and brain.relocation.get("kind","")=="defensive_counter","French reserve can plan a paid road approach and a local assault")
 check(view==before and dispatch(e,action) and e.state.units[0].ap==12,"approach pays one PA and really reserves the assault budget")
 action=brain.choose(observed(e));check(action.kind=="assault" and action.unit=="fr_8" and dispatch(e,action),"queued counterattack is revalidated and really executed")
 check(e.state.units[0].ap==0 and e.validate(e.state),"move plus infantry assault spends exactly the four native PA")
 # No suicidal assault, offensive use of a garrison or invented PA.
 e=small(["fr_8","pru_37","qg_fr_Pellé"],[[11,6],[12,6],[10,2]])
 e.pack.map.tiles[e.unit_cell(e.state.units[1])]="village";e.state.units[1].entrenched=true
 view=observed(e);var p=Planning.new(view.pack,view.state);var d=Defence.new();d.prepare(p,Links.strict_networks(p,0));brain=bot();brain.settings=profiles.hard
 check(Counter.choose(p,d,brain).is_empty(),"unfavourable assault on a fortified full-strength regiment is rejected")
 e=small(["fr_8","fr_7","fr_9","fr_14","qg_fr_Pellé","pru_54"],[[12,5],[11,5],[13,10],[18,6],[11,3],[13,5]])
 e.state.units[0].ap=10;view=observed(e);p=Planning.new(view.pack,view.state);d=Defence.new();d.prepare(p,Links.strict_networks(p,0));brain=bot();brain.settings=profiles.hard
 check(Counter.choose(p,d,brain,true).is_empty(),"two-and-a-half PA cannot bypass the three-PA infantry assault cost")
 e.state.units[0].ap=16;e.state.units[0].river_halt=true;view=observed(e);p=Planning.new(view.pack,view.state);d=Defence.new();d.prepare(p,Links.strict_networks(p,0))
 check(Counter.choose(p,d,brain,true).is_empty(),"a river-halted unit receives no new assault exception")
 # A pending approach is a proposal, never an exemption from fresh links.
 e=small(["fr_8","art_fr_Pellé0","fr_7","fr_9","fr_14","qg_fr_Pellé","pru_54"],[[13,11],[15,9],[11,5],[13,10],[18,6],[11,11],[14,9]])
 e.state.units[1].done=false;e.state.units[1].deployed=true;brain=bot();action=brain.choose(observed(e))
 check(action.kind=="move" and dispatch(e,action),"repeatable paid counterattack approach")
 view=observed(e);view.state.units[0].command_ok=false;action=brain.choose(view)
 check(not (action.kind=="assault" and action.get("unit","")=="fr_8"),"new loss of command cancels the queued optional counterattack")
 print("V76 DEFENSIVE COUNTERS ",checks-failures,"/",checks);quit(1 if failures else 0)
