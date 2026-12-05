extends "res://tests/v43/simulate_v70.gd"
const Reference75=preload("res://tests/reference_v75/tactical_ai.gd")
func sector():
 var p=data.duplicate(true);p.units=[]
 var ids=["fr_7","fr_8","fr_9","fr_10","fr_14","fr_15","qg_fr_Pellé","qg_fr_Raoult","art_fr_Pellé0","art_fr_Raoult0","pru_36","pru_37","pru_38","pru_39","pru_40","pru_42","pru_54","qg_pr_Sandrart","qg_pr_Schmidt","art_pr_Sandrart0","art_pr_Schmidt0"]
 var cells=[[11,5],[12,6],[12,8],[14,8],[18,6],[17,7],[11,3],[15,4],[11,7],[16,6],[12,13],[13,13],[14,13],[14,14],[13,14],[11,14],[21,7],[12,16],[15,16],[11,15],[15,15]]
 for k in range(ids.size()):
  for u in data.units:
   if u.id==ids[k]:var copy=u.duplicate(true);copy.cell=cells[k];copy.arrival_turn=1;p.units.append(copy)
 return p
func _initialize():
 var args=OS.get_cmdline_user_args();var policy=args[0];var kind=args[1];var out=args[2];var last=int(args[3]);var seed_value=int(args[4]);var style=int(args[5])
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var e=Rules.new(sector() if kind=="sector" else data)
 if kind in ["full_t2","full_t5","full_t8"]:
  var checkpoint=int(kind.trim_prefix("full_t"));e.state=JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/v701/v70_ai_T%d.json"%checkpoint));e.normalize()
 else:e.new_game(1,"hard");e.state.seed=seed_value;e.state.ai_style=style
 var initial=e.state.duplicate(true);var french=Reference75.new() if policy=="v75" else bot();french.profiles=profiles;var prussian=Reference75.new();prussian.profiles=profiles
 check(e.validate(e.state),"initial state valid")
 var report={"policy":policy,"scenario":kind,"units":e.state.units.size(),"seed":e.state.seed,"style":e.state.ai_style,"start_turn":e.state.turn,"last_turn":last,"starting_hash":JSON.stringify(initial).sha256_text(),"protocol":"V75 reference versus French Hard based on V75 plus targeted safeguards, fixed active V75PrussianHard, same sanitized information and native rules. Sector: synthetic21 original-stat units on original map with declared changed positions/arrivals. Full_t8: original95-unit chronological simulation checkpoint, French activation only. Full: chronological95-unit actual initial scenario, all native arrivals, active fixed Prussian V75. Not a human replay.","phases":[],"actions":[],"complete":false}
 var clock=Time.get_ticks_msec()
 if args.size()>6:
  var previous=JSON.parse_string(FileAccess.get_file_as_string(args[6]));var cutoff=previous.actions.size();var phase_start=0;var phase_state=e.state.duplicate(true);var phase_plan={}
  check(previous.starting_hash==report.starting_hash and previous.policy in ["v75","v78"],"same original V75 initial state")
  for k in range(previous.actions.size()):
   var row=previous.actions[k]
   if int(row.side)==0:
    var view=e.observation(0);var before=view.duplicate(true);var actual=french.choose(view)
    check(view==before,"French prefix decision sees immutable observation")
    if JSON.parse_string(JSON.stringify(actual))!=row.action:
     cutoff=phase_start
     print("FIRST CHANGED FRENCH DECISION T",row.turn," old ",row.action," new ",actual)
     e=Rules.new(data,phase_state)
     check(JSON.parse_string(JSON.stringify(e.state))==JSON.parse_string(JSON.stringify(phase_state)),"exact native state restored at completed phase boundary")
     french=bot();french.profiles=profiles;french.relocation=phase_plan.duplicate(true)
     break
   check(dispatch(e,row.action) and e.validate(e.state),"unchanged prefix executes through native engine")
   if row.action.kind=="end":
    phase_start=k+1;phase_state=e.state.duplicate(true);phase_plan=french.relocation.duplicate(true)
  report.actions=previous.actions.slice(0,cutoff).duplicate(true);report.phases=[]
  var count=0;var prior_ms=0
  for phase in previous.phases:
   var size=0
   for key in phase.orders:
    if key!="unused_ap_quarters":size+=int(phase.orders[key])
   if count+size>cutoff:break
   count+=size;report.phases.append(phase.duplicate(true));prior_ms+=int(phase.phase_ms)
  check(count==cutoff and (cutoff==0 or report.actions[-1].action.kind=="end"),"new policy resumes at an exact completed-phase boundary")
  report.resumed_native_prefix_orders=cutoff;report.French_prefix_decisions_verified_equal=true;clock-=prior_ms
  print("V75 PREFIX VERIFIED ",cutoff," native orders, ",report.phases.size()," phases; resume T",e.state.turn,"/",e.state.side)
 while not e.state.finished and int(e.state.turn)<=last and failures==0:
  var side=int(e.state.side);var turn=int(e.state.turn);var start=e.state.events.size();var orders={};var ended=false;var phase_clock=Time.get_ticks_msec();var chosen_ms=0;var used={};var available=0;var initial_ap=0
  for n in range(e.state.units.size()):
   if e.alive(n) and int(e.state.units[n].side)==side:available+=1;initial_ap+=int(e.state.units[n].ap)
  for k in range(400):
   var view=e.observation(side);view.state.ai_difficulty="hard";var before=view.duplicate(true);var stamp=Time.get_ticks_msec()
   var action=french.choose(view) if side==0 else prussian.choose(view);var elapsed=Time.get_ticks_msec()-stamp;chosen_ms+=elapsed
   report.actions.append({"turn":turn,"side":side,"action":action,"ms":elapsed})
   if k%20==0:print("V78 DECISION ",policy," ",kind," ",turn,"/",side," #",k," ",action.kind," ",elapsed,"ms")
   check(view==before,"observation immutable")
   if action.kind=="end":
    var unused=0
    for u in e.state.units:
     if int(u.side)==side and u.strength>0:unused+=int(u.ap)
    orders.unused_ap_quarters=unused
   else:used[action.unit]=true
   check(dispatch(e,action) and e.validate(e.state),"native legal order "+JSON.stringify(action))
   orders[action.kind]=int(orders.get(action.kind,0))+1
   if action.kind=="end" or failures>0:ended=action.kind=="end";break
  check(ended,"phase completes below action cap")
  var cannon=0;var rifle=0;var cannon_loss=0;var rifle_loss=0
  for k in range(start,e.state.events.size()):
   var ev=e.state.events[k]
   if ev.kind!="fire" or int(ev.side)!=side:continue
   if ev.cannon:cannon+=1;cannon_loss+=int(ev.loss)
   elif not e.headquarters(ev.shooter) and not e.cavalry(ev.shooter):rifle+=1;rifle_loss+=int(ev.loss)
  var entrenched=0;var living_hqs=0;var command_cut=0
  for n in range(e.state.units.size()):
   var u=e.state.units[n]
   if int(u.side)!=0 or not e.alive(n):continue
   if u.get("entrenched",false):entrenched+=1
   if e.headquarters(n):living_hqs+=1
   if not u.get("command_ok",true):command_cut+=1
  report.phases.append({"entrenched":entrenched,"living_hqs":living_hqs,"command_cut":command_cut,"turn":turn,"side":side,"orders":orders,"cannon":cannon,"rifle":rifle,"cannon_losses":cannon_loss,"rifle_losses":rifle_loss,"acting_units":used.size(),"available_units":available,"starting_ap_quarters":initial_ap,"choose_ms":chosen_ms,"phase_ms":Time.get_ticks_msec()-phase_clock,"french":report_state(e),"losses":[e.losses(0),e.losses(1)],"prisoners":[e.prisoners(0),e.prisoners(1)],"objectives":e.state.objective_owners.duplicate()})
  report.checks=checks;report.failures=failures
  var f=FileAccess.open(out,FileAccess.WRITE);f.store_string(JSON.stringify(report));f.close()
  print("V78 PHASE ",policy," ",kind," ",JSON.stringify(report.phases[-1]))
  if kind=="full_t8":break # French-only checkpoint; never a complete 95-unit battle.
 report.complete=failures==0 and (kind=="full_t8" and report.phases.size()==1 or e.state.finished or int(e.state.turn)>last);report.finished=e.state.finished;report.result=e.result_for(1);report.history=e.state.battle_history;report.elapsed_ms=Time.get_ticks_msec()-clock;report.checks=checks;report.failures=failures
 var f=FileAccess.open(out,FileAccess.WRITE);f.store_string(JSON.stringify(report,"\t"));f.close();f=FileAccess.open(out+".state.json",FileAccess.WRITE);f.store_string(JSON.stringify(e.state));f.close()
 print("V78 COMPARISON ",checks-failures,"/",checks);quit(1 if failures else 0)
