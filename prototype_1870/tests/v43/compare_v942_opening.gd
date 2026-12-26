extends "res://tests/v43/test_v942_niederwald.gd"
# Controlled arrival-sector test on the real terrain. Other French units and
# the distant Prussian pair hold position; this is not a full battle replay.
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles_v75.json"))
 var ids=["fr_16","fr_17","fr_18","fr_19"];var report={"protocol":"Three native French activations T3-T5 in a controlled thirteen-unit sector, original map and four Lartigue infantry arrival positions, all unrelated units held; distant Prussians stationary. Not a complete battle, not the screenshot replay.","policies":{}}
 for tag in ["v94_1","v94_2"]:
  var e=eastern942(ids);var brain=Hard94.new() if tag=="v94_1" else bot();brain.profiles=profiles
  var result={"starting_hash":JSON.stringify(e.state).sha256_text(),"orders":[],"phases":[]}
  for turn in range(3):
   var ended=false
   for step in range(100):
    var view=observed(e);var before=view.duplicate(true);var a=brain.choose(view)
    result.orders.append({"turn":e.state.turn,"action":a.duplicate(true)})
    check(view==before and dispatch(e,a) and e.validate(e.state),"matched opening pays every native order and preserves observation")
    if a.kind=="end":ended=true;break
   check(ended,"matched opening phase ends without cycling")
   var phase={"turn":int(e.state.turn),"units":[],"inside":0,"dug_inside":0,"enclosed":0}
   for id in ids:
    var n=e.unit_index(id);var u=e.state.units[n];var wood=Woods94.context(e);var inside=wood.cells.has(e.unit_cell(u))
    phase.units.append({"id":id,"cell":u.cell.duplicate(),"inside":inside,"entrenched":u.entrenched,"ap":u.ap,"command":u.command_ok,"supply":u.supply_ok,"encircled":u.encircled})
    phase.inside+=int(inside);phase.dug_inside+=int(inside and u.entrenched);phase.enclosed+=int(u.encircled)
   result.phases.append(phase);print(tag," ",phase)
   e.end_side()
   for u in e.state.units:u.done=str(u.id) not in ids
  report.policies[tag]=result
 check(report.policies.v94_1.starting_hash==report.policies.v94_2.starting_hash,"both policies start on the same board with the same seed")
 check(report.policies.v94_2.phases[-1].dug_inside==4 and report.policies.v94_2.phases[-1].enclosed==0,"four local regiments reach and entrench in viable forest positions in the controlled opening")
 report.checks=checks;report.failures=failures
 var args=OS.get_cmdline_user_args()
 if not args.is_empty():var f=FileAccess.open(args[0],FileAccess.WRITE);f.store_string(JSON.stringify(report));f.close()
 print("V94.2 MATCHED EASTERN OPENING ",checks-failures,"/",checks);quit(1 if failures else 0)
