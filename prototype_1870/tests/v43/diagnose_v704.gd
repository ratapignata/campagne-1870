extends "res://tests/v43/simulate_v704.gd"
func _initialize():
 var args=OS.get_cmdline_user_args();var source=JSON.parse_string(FileAccess.get_file_as_string(args[0]))
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"))
 var e=Rules.new(sector() if source.scenario=="sector" else data)
 if source.scenario=="full_t2":e.state=JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/v701/v70_ai_T2.json"));e.normalize()
 else:e.new_game(1,"hard");e.state.seed=int(source.seed);e.state.ai_style=int(source.style)
 check(JSON.stringify(e.state).sha256_text()==source.starting_hash,"exact simulation start")
 var result=[];var start=0;var checkpoint_applied=false
 for item in source.actions:
  if source.get("checkpoint_before_T9",false) and not checkpoint_applied and int(e.state.turn)==9:
   e.state=JSON.parse_string(JSON.stringify(e.state));e.normalize();checkpoint_applied=true
   check(e.validate(e.state),"replay includes the declared native save/reload checkpoint before T9")
  if item.action.kind=="end" and int(e.state.side)==0:
   var view=e.observation(0);var plan=load("res://war_engine/ai/planning_engine.gd").new(view.pack,view.state)
   for n in range(e.state.units.size()):
    if not e.alive(n) or not e.artillery(n) or int(e.state.units[n].side)!=0:continue
    var u=e.state.units[n];var shots=0
    for k in range(start,e.state.events.size()):
     var event=e.state.events[k]
     if event.kind=="fire" and int(event.shooter)==n and int(event.side)==0:shots+=1
    var j=plan.unit_index(u.id);var v=plan.state.units[j];var actual_ap=int(v.ap);var done=bool(v.done);var deployed=bool(v.deployed)
    v.ap=plan.max_ap(j);v.done=false;v.deployed=true
    var future=[]
    for target in range(plan.state.units.size()):
     if plan.fire_status(j,target)=="ok":future.append(plan.state.units[target].id)
    v.ap=actual_ap;v.done=done;v.deployed=deployed
    var orders=[]
    for order in source.actions:
     if int(order.turn)==int(e.state.turn) and int(order.side)==0 and order.action.get("unit","")==u.id:orders.append(order.action.kind)
    result.append({"turn":e.state.turn,"unit":u.id,"cell":u.cell.duplicate(),"shots":shots,"orders":orders,"ap_quarters":u.ap,"deployed":u.deployed,"ammo_level":u.ammo_level,"command_ok":u.command_ok,"supply_ok":u.supply_ok,"morale":u.morale,"known_next_activation_targets":future})
  check(dispatch(e,item.action),"replay recorded native order")
  if item.action.kind=="end":start=e.state.events.size()
 check(e.validate(e.state),"replayed final state valid")
 var replay_state=FileAccess.open(args[1]+".state.json",FileAccess.WRITE);replay_state.store_string(JSON.stringify(e.state));replay_state.close()
 if args.size()>2:check(JSON.parse_string(JSON.stringify(e.state))==JSON.parse_string(FileAccess.get_file_as_string(args[2])),"combined chronological replay matches every saved JSON value")
 var f=FileAccess.open(args[1],FileAccess.WRITE);f.store_string(JSON.stringify({"checks":checks,"failures":failures,"guns":result},"\t"));f.close()
 print("V704 GUN DIAGNOSTIC REPLAY ",checks-failures,"/",checks);quit(1 if failures else 0)
