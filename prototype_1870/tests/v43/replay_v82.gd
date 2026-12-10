extends "res://tests/v43/simulate_v82.gd"
const SupplyReplay=preload("res://war_engine/core/support.gd")
func _initialize():
 var args=OS.get_cmdline_user_args();var report=JSON.parse_string(FileAccess.get_file_as_string(args[0]));data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"))
 var e=Rules.new(sector_reserves() if report.scenario=="sector26" else sector() if report.scenario=="sector" else data)
 e.new_game(1,"hard");e.state.seed=int(report.seed);e.state.ai_style=int(report.style)
 check(JSON.stringify(e.state).sha256_text()==report.starting_hash,"exact declared initial state")
 var phases=[];var missed_at_end=[];var recoveries_with_shot=[]
 for row in report.actions:
  e.observation(int(row.side))
  if int(row.side)==0 and row.action.kind in ["end","rest"]:
   for n in range(e.state.units.size()):
    if not e.can_act(n) or e.headquarters(n) or e.cavalry(n):continue
    if row.action.kind=="rest" and str(e.state.units[n].id)!=str(row.action.unit):continue
    var targets=[]
    for j in range(e.state.units.size()):
     if e.fire_status(n,j)=="ok":targets.append(str(e.state.units[j].id))
    if targets.is_empty():continue
    var opportunity={"turn":row.turn,"unit":e.state.units[n].id,"cannon":e.artillery(n),"ap_quarters":e.state.units[n].ap,"targets":targets}
    if row.action.kind=="end":missed_at_end.append(opportunity)
    else:recoveries_with_shot.append(opportunity)
  check(dispatch(e,row.action) and e.validate(e.state),"recorded native order replays legally")
  if row.action.kind!="end":continue
  var blocked=false;var links=SupplyReplay.strict_networks(e,0);var blockers=SupplyReplay.link_blockers(e,0)
  for c in e.pack.rules.support.supply_sources[0]:
   if blockers.has(e.index(Vector2i(int(c[0]),int(c[1])))):blocked=true
  var supplied=0;var commanded=0;var alive=0
  for n in range(e.state.units.size()):
   var u=e.state.units[n]
   if int(u.side)!=0 or not e.alive(n):continue
   alive+=1;var link=SupplyReplay.strict_report(e,n,links)
   if link.supply_ok:supplied+=1
   if link.command_ok:commanded+=1
  phases.append({"turn":row.turn,"side_just_finished":row.side,"source_blocked":blocked,"supplied_French_units":supplied,"commanded_French_units":commanded,"living_French_units":alive})
 var saved=JSON.parse_string(FileAccess.get_file_as_string(args[0]+".state.json"))
 check(JSON.parse_string(JSON.stringify(e.state))==saved,"replayed native endpoint equals recorded full final state")
 var result={"seed":report.seed,"policy":report.policy,"scenario":report.scenario,"checks":checks,"failures":failures,"native_replay_of_recorded_synthetic_orders":true,"no_new_AI_simulation":true,"personal_human_replay":false,"phases":phases,"source_blocked_phase_ends":0,"source_blocked_French_phase_ends":0,"legal_shooters_left_at_end":missed_at_end,"recoveries_despite_legal_shot":recoveries_with_shot}
 for row in phases:
  if row.source_blocked:
   result.source_blocked_phase_ends+=1
   if int(row.side_just_finished)==0:result.source_blocked_French_phase_ends+=1
 var f=FileAccess.open(args[1],FileAccess.WRITE);f.store_string(JSON.stringify(result,"\t"));f.close();print("V82 NATIVE REPLAY ",checks-failures,"/",checks," blocked phase ends ",result.source_blocked_phase_ends);quit(1 if failures else 0)
