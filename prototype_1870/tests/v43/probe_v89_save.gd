extends "res://tests/test_ai_compat0833.gd"
# Read-only external-save continuation. Input and output paths are explicit
# user arguments; no personal save is bundled with the source archive.
func _initialize():
 var args=OS.get_cmdline_user_args()
 if args.size()<2:printerr("Expected input export and output report paths");quit(1);return
 var raw=FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json");data=JSON.parse_string(raw);profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var e=Rules.new(data);var sha=FileAccess.get_sha256(args[0]);var store=Store.new(args[0],raw.sha256_text());assert(store.load_game(e));var initial=e.state.duplicate(true);var ai=bot();var actions=[];var decision_ms=[];var start=Time.get_ticks_msec()
 for k in range(200):
  var view=e.observation(0);var snapshot=view.duplicate(true);var stamp=Time.get_ticks_msec();var action=ai.choose(view);decision_ms.append(Time.get_ticks_msec()-stamp)
  assert(view==snapshot);assert(dispatch(e,action));assert(e.validate(e.state));actions.append(action)
  print("CONTINUE #",k," ",action.kind," ",action.get("unit","")," ms ",decision_ms[-1])
  if action.kind=="end":break
 var counts={};var counters={"cannon":0,"rifle":0,"charge":0}
 for a in actions:counts[a.kind]=int(counts.get(a.kind,0))+1
 for event in e.state.events.slice(initial.events.size()):
  if int(event.side)!=0:continue
  if event.kind=="fire":counters["cannon" if event.cannon else "rifle"]+=1
  if event.kind=="charge":counters.charge+=1
 var units=[]
 for u in e.state.units:
  if int(u.side)==0 and int(u.strength)>0:units.append({"id":u.id,"cell":u.cell,"entrenched":u.entrenched,"command":u.command_ok,"supply":u.supply_ok,"encircled":u.encircled,"morale":u.morale,"strength":u.strength})
 var report={"turn_started":initial.turn,"side_started":initial.side,"turn_ended":e.state.turn,"side_ended":e.state.side,"completed_French_activation":int(e.state.side)==1,"actions":actions,"counts":counts,"fires":counters,"survivors":units,"max_decision_ms":decision_ms.max(),"decision_ms":decision_ms,"total_ms":Time.get_ticks_msec()-start,"original_unchanged":FileAccess.get_sha256(args[0])==sha,"human_replay":false,"assumption":"Continue only the remaining French T13 activation; do not invent further Prussian player orders."}
 var f=FileAccess.open(args[1],FileAccess.WRITE);f.store_string(JSON.stringify(report,"  "));f.close();print("CONTINUATION ",args[1]," ",counts," ",counters," complete ",report.completed_French_activation);quit(0 if report.completed_French_activation else 1)
