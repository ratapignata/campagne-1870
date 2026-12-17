extends "res://tests/test_ai_compat0833.gd"
const Before88=preload("res://war_engine/ai/french_hard_v88.gd")
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var args=OS.get_cmdline_user_args()
 if args.is_empty():printerr("Expected output path, optionally v88_1");quit(1);return
 var e=Rules.new(data);e.new_game(1,"hard");e.state.seed=769233;e.state.ai_style=1;var brain=Before88.new() if args.size()>1 and args[1]=="v88_1" else bot();brain.profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles_v75.json")) if args.size()>1 and args[1]=="v88_1" else profiles;var actions=[];var hash_value=JSON.stringify(e.state).sha256_text();var completed=false
 for k in range(250):
  var view=e.observation(0);var before=view.duplicate(true);var a=brain.choose(view);assert(view==before);assert(dispatch(e,a));assert(e.validate(e.state));actions.append(a)
  print("OPENING #",k," ",a.kind," ",a.get("unit",""))
  if a.kind=="end":completed=true;break
 var dug=[]
 for n in range(e.state.units.size()):
  if e.alive(n) and e.state.units[n].side==0 and not e.artillery(n) and not e.cavalry(n) and not e.headquarters(n) and e.state.units[n].entrenched:dug.append(e.state.units[n].id)
 var report={"protocol":"Original 95-unit scenario, French opening activation T1, native fog and no Prussian player orders; not a full battle.","initial_hash":hash_value,"actions":actions,"dug_infantry":dug,"completed":completed}
 var f=FileAccess.open(args[0],FileAccess.WRITE);f.store_string(JSON.stringify(report,"  "));f.close();quit(0 if completed else 1)
