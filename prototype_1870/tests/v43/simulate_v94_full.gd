extends SceneTree
const Rules=preload("res://war_engine/core/engine.gd")
const AI=preload("res://war_engine/ai/tactical_ai.gd")
const Planning=preload("res://war_engine/ai/planning_engine.gd")
const Store=preload("res://war_engine/platform/save_store.gd")
const Planning94=preload("res://war_engine/ai/planning_engine.gd")
const Wood94=preload("res://war_engine/ai/french_woodland_v94.gd")
var checks=0
var failures=0
func check(ok: bool,label: String):
 checks+=1
 if not ok:failures+=1;printerr("FAIL ",label)
func dispatch(e,a: Dictionary) -> bool:
 var n=e.unit_index(str(a.get("unit","")))
 match a.kind:
  "end":e.end_side();return true
  "move":return e.move(n,a.path) in ["moved","capture","discovered"]
  "fire":return e.fire(n,e.unit_index(a.target)).status=="ok"
  "assault":return e.assault(n,e.unit_index(a.target)).status=="ok"
  "formation":return e.change_formation(n,a.formation)
  "rally":return e.rally(n)
  "rest":return e.rest(n)
  "entrench":return e.entrench(n)
  "deploy","limber":return e.toggle_deployment(n)
 return false
func guns(e) -> Array:
 var view=e.observation(0);var p=Planning.new(view.pack,view.state);var out=[]
 for n in range(p.state.units.size()):
  var u=p.state.units[n]
  if int(u.side)!=0 or not p.artillery(n):continue
  var active=[]
  for j in range(p.state.units.size()):
   if p.fire_status(n,j)=="ok":active.append(p.state.units[j].id)
  var deployed=bool(u.deployed);var ap=int(u.ap);var done=bool(u.done)
  u.deployed=true;u.ap=p.max_ap(n);u.done=false
  var potential=[]
  for j in range(p.state.units.size()):
   if p.fire_status(n,j)=="ok":potential.append(p.state.units[j].id)
  u.deployed=deployed;u.ap=ap;u.done=done
  out.append({"id":u.id,"cell":u.cell,"ap_quarters":ap,"deployed":deployed,"done":done,"strength":u.strength,"morale":u.morale,"ammo":u.ammo_level,"command":u.get("command_ok",true),"supply":u.get("supply_ok",true),"legal_current_targets":active,"future_deployed_targets":potential,"legality_reason":"fire_available" if not active.is_empty() else "no_AP_or_inactive" if ap<int(p.weapon(n).ap) or done else "needs_deployment" if not deployed else "no_native_legal_visible_target"})
 return out
func town(e,goal_id: String="elsasshausen") -> Dictionary:
 var at=-1
 for point in e.objective_definitions():
  if str(point.id)==goal_id:at=e.objective_cell(point)
 var n=e.unit_at(at);var candidates=[]
 if e.state.objective_owners.get(goal_id,-1)==0 and n<0:
  for k in range(e.state.units.size()):
   var u=e.state.units[k]
   if int(u.side)!=0 or e.headquarters(k) or e.artillery(k) or e.cavalry(k) or not e.can_act(k) or not e.objective_at(e.unit_cell(u)).is_empty():continue
   if e.reach(k).costs.has(at):candidates.append(u.id)
 return {"owner":e.state.objective_owners.get(goal_id,-1),"occupant":str(e.state.units[n].id) if n>=0 else "","strength":int(e.state.units[n].strength) if n>=0 else 0,"vacant":n<0,"native_legal_infantry_candidates":candidates}
func woodland_status(e) -> Array:
 var observed=e.observation(0);var p=Planning94.new(observed.pack,observed.state);var c=Wood94.context(p);var guns=[];var result=[]
 for n in range(p.state.units.size()):
  if int(p.state.units[n].side)==1 and p.artillery(n):guns.append(n)
 for n in range(e.state.units.size()):
  var u=e.state.units[n]
  if int(u.side)!=0 or not e.alive(n) or e.artillery(n) or e.cavalry(n) or e.headquarters(n):continue
  var at=e.unit_cell(u)
  if not c.cells.has(at) and not str(u.id) in ["fr_15","fr_16","fr_17","fr_18","fr_19"]:continue
  var k=p.unit_index(str(u.id));var exposure=Wood94.gun_exposure(p,{"threats":guns},k,p.unit_cell(p.state.units[k]),c) if k>=0 else 0.0
  result.append({"id":u.id,"cell":u.cell.duplicate(),"strength":u.strength,"in_Niederwald_wood":c.cells.has(at),"entrenched":u.entrenched,"command":u.command_ok,"supply":u.supply_ok,"encircled":u.encircled,"observed_gun_potential_loss":exposure})
 return result
func save_report(report: Dictionary,out: String):
 report.checks=checks;report.failures=failures
 var f=FileAccess.open(out+".tmp",FileAccess.WRITE);f.store_string(JSON.stringify(report));f.close()
 DirAccess.rename_absolute(out+".tmp",out)
func _initialize():
 var args=OS.get_cmdline_user_args();var label=args[0];var out=args[1];var seed_value=int(args[2]);var mode=str(args[3]) if args.size()>3 else "hard"
 var raw=FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json");var pack=JSON.parse_string(raw)
 var e=Rules.new(pack);e.new_game(1,mode);e.state.seed=seed_value;e.state.ai_style=int(args[4]) if args.size()>4 else 1
 var profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"));var french=AI.new();var prussian=AI.new();french.profiles=profiles;prussian.profiles=profiles
 check(e.state.units.size()==95 and e.initial_force(1)==95000 and e.initial_force(0)==45550,"original full scenario, all95 units and95000 Prussians")
 check(e.battle_turn_limit()==20 and e.validate(e.state),"native20turn initial state valid")
 check(is_equal_approx(e.french_fire_received_factor(),0.75 if mode=="hard" else 0.85),"retained V87 fire protection")
 var report={"label":label,"runtime_version":Engine.get_version_info().string,"application_version":ProjectSettings.get_setting("application/config/version"),"mode":mode,"seed":seed_value,"style":e.state.ai_style,"units":95,"initial_forces":[e.initial_force(0),e.initial_force(1)],"starting_hash":JSON.stringify(e.state).sha256_text(),"pack_hash":raw.sha256_text(),"French_fire_received_factor":e.french_fire_received_factor(),"protocol":"Full chronological original95unit scenario fromT1 throughT20, native map, positions, reinforcements, logistics, fog and combat. Both sides use the actual tactical_ai controller with sanitized observations; active PrussianHard. Fixed seed/style, no human-order replay, no synthetic setup. Each native action, state and immutable observation checked. Reports at phase boundaries. Gun targets are native legality diagnoses, not invented AI intentions.","actions":[],"phases":[],"complete":false}
 var compiled={}
 for folder in ["res://war_engine/ai","res://war_engine/core"]:
  for file in DirAccess.get_files_at(folder):
   if file.ends_with(".gdc"):compiled[(folder+"/"+file).trim_prefix("res://")]=FileAccess.get_sha256(folder+"/"+file)
 report.runtime_compiled_scripts=compiled
 var clock=Time.get_ticks_msec()
 var prior={};var checkpoint={};var replayed=0;var restored_phases=0
 if FileAccess.file_exists(out+".checkpoint.json"):
  checkpoint=JSON.parse_string(FileAccess.get_file_as_string(out+".checkpoint.json"))
  prior=checkpoint.report
 elif FileAccess.file_exists(out):prior=JSON.parse_string(FileAccess.get_file_as_string(out))
 if not prior.is_empty():
  check(not prior.complete and int(prior.failures)==0,"resume only a valid incomplete battle")
  check(prior.starting_hash==report.starting_hash and prior.pack_hash==report.pack_hash,"resume exact original scenario and starting state")
  check(prior.runtime_compiled_scripts==compiled,"resume identical compiled AI and core")
  if failures>0:quit(1);return
  if not checkpoint.is_empty():
   check(JSON.stringify(checkpoint.state).sha256_text()==checkpoint.state_sha256,"checkpoint checksum")
   e=Rules.new(pack,checkpoint.state);e.normalize();e.refresh_intel()
   check(e.validate(e.state) and JSON.parse_string(JSON.stringify(e.state))==checkpoint.state,"native checkpoint full-state restoration")
   french.relocation=checkpoint.french_relocation;prussian.relocation=checkpoint.prussian_relocation
  else:
   # Older runs recorded all decisions but only wrote game saves at T1/10/20.
   # Reconstruct the last completed boundary by paying EVERY recorded native
   # order again, checking actor cell/AP and the checkpoint's public totals.
   check(not prior.actions.is_empty() and prior.actions[-1].action.kind=="end","record ends at a completed phase")
   for row in prior.actions:
    check(int(e.state.turn)==int(row.turn) and int(e.state.side)==int(row.side),"replay chronological side and turn")
    var a=row.action;var actor=e.unit_index(str(a.get("unit","")))
    if actor>=0:
     var cell=e.cell(e.unit_cell(e.state.units[actor]))
     check(cell==Vector2i(int(row.cell_before[0]),int(row.cell_before[1])) and int(e.state.units[actor].ap)==int(row.AP_before),"replay exact actor cell and AP")
    check(dispatch(e,a) and e.validate(e.state),"replay paid native order")
    replayed+=1
    if failures>0:quit(1);return
  var last=prior.phases[-1]
  check(e.losses(0)==int(last.losses[0]) and e.losses(1)==int(last.losses[1]) and e.prisoners(0)==int(last.prisoners[0]) and e.prisoners(1)==int(last.prisoners[1]),"reconstructed casualties and prisoners match")
  for goal in last.objectives:check(int(e.state.objective_owners[goal])==int(last.objectives[goal]),"reconstructed objective ownership")
  var final_checkpoint=bool(e.state.finished) and prior.phases.size()==40 and int(last.turn)==20 and int(last.side)==1
  check(final_checkpoint or (int(e.state.side)==1-int(last.side) and int(e.state.turn)==int(last.turn)+(1 if int(last.side)==1 else 0)),"reconstructed next phase or already completed final checkpoint")
  if failures>0:quit(1);return
  restored_phases=prior.phases.size();checks+=int(prior.checks);report=prior
  if not report.has("resume_events"):report.resume_events=[]
  report.resume_events.append({"restored_phases":restored_phases,"native_orders_replayed":replayed,"method":"native checkpoint" if not checkpoint.is_empty() else "validated native replay of previously recorded AI orders","controller_reconstruction":"fresh at completed phase boundary; old relocation plans cannot survive a change of side/turn"})
  report.protocol+=" Resumed after Cloud interruption at completed phase boundaries with native replay/checkpoint validation; no human orders invented."
  print("FULL95 RESUMED ",label," phases ",restored_phases," native orders replayed ",replayed)
 while not e.state.finished and int(e.state.turn)<=20 and failures==0:
  var side=int(e.state.side);var turn=int(e.state.turn);var start=e.state.events.size();var orders={};var phase_clock=Time.get_ticks_msec();var end=false;var start_guns=guns(e) if side==0 else [];var end_guns=[];var end_town={};var start_town=town(e) if side==0 else {};var end_major={};var start_major=town(e,"froeschwiller") if side==0 else {};var chosen_ms=0;var used={};var inactive_with_fire=[];var infantry_dug_before_end=0
  for step in range(600):
   var view=e.observation(side);var before=view.duplicate(true);var stamp=Time.get_ticks_msec();var a=french.choose(view) if side==0 else prussian.choose(view);var ms=Time.get_ticks_msec()-stamp;chosen_ms+=ms
   var progress=FileAccess.open(out+".progress.log",FileAccess.READ_WRITE if FileAccess.file_exists(out+".progress.log") else FileAccess.WRITE);progress.seek_end();progress.store_line("T"+str(turn)+"/"+str(side)+" #"+str(step)+" "+JSON.stringify(a)+" "+str(ms)+"ms");progress.close()
   var actor=e.unit_index(str(a.get("unit","")))
   report.actions.append({"turn":turn,"side":side,"action":a,"ms":ms,"cell_before":e.state.units[actor].cell.duplicate() if actor>=0 else [],"terrain_before":str(e.pack.map.tiles[e.unit_cell(e.state.units[actor])]) if actor>=0 else "","AP_before":int(e.state.units[actor].ap) if actor>=0 else -1})
   if step%5==0 or ms>10000:print("FULL95 ",label," T",turn,"/",side," #",step," ",a.kind," ",ms,"ms")
   check(view==before,"observation immutable")
   if a.kind=="end":
    if side==0:
     end_guns=guns(e);end_town=town(e);end_major=town(e,"froeschwiller")
     for k in range(e.state.units.size()):
      if int(e.state.units[k].side)==0 and e.alive(k) and e.state.units[k].get("entrenched",false) and not e.artillery(k) and not e.cavalry(k) and not e.headquarters(k):infantry_dug_before_end+=1
    var unused=0
    for n in range(e.state.units.size()):
     var u=e.state.units[n]
     if int(u.side)!=side or not e.alive(n):continue
     unused+=int(u.ap)
     for j in range(e.state.units.size()):
      if e.fire_status(n,j)=="ok":inactive_with_fire.append(u.id);break
    orders.unused_ap_quarters=unused
   else:used[a.unit]=true
   check(dispatch(e,a) and e.validate(e.state),"native order "+JSON.stringify(a))
   report.actions[-1].cell_after=e.state.units[actor].cell.duplicate() if actor>=0 else []
   report.actions[-1].AP_after=int(e.state.units[actor].ap) if actor>=0 else -1
   orders[a.kind]=int(orders.get(a.kind,0))+1
   if a.kind=="end" or failures>0:end=a.kind=="end";break
  check(end,"phase completes below600actions")
  var rifle=0;var cannon=0;var rifle_losses=0;var cannon_losses=0
  for k in range(start,e.state.events.size()):
   var ev=e.state.events[k]
   if ev.kind!="fire" or int(ev.side)!=side:continue
   if ev.cannon:cannon+=1;cannon_losses+=int(ev.loss)
   elif not e.headquarters(ev.shooter) and not e.cavalry(ev.shooter):rifle+=1;rifle_losses+=int(ev.loss)
  var remaining=[0,0];var arrived=[0,0];var live_guns=0;var live_hq=0;var dug=0;var dug_infantry=0
  for n in range(e.state.units.size()):
   var u=e.state.units[n];remaining[int(u.side)]+=int(u.strength)
   if not u.pending:arrived[int(u.side)]+=1
   if int(u.side)==0 and e.alive(n):
    if e.artillery(n):live_guns+=1
    if e.headquarters(n):live_hq+=1
    if u.get("entrenched",false):
     dug+=1
     if not e.artillery(n) and not e.cavalry(n) and not e.headquarters(n):dug_infantry+=1
  var cuts=[];var enclosed=[];var digs_by_terrain={}
  for n in range(e.state.units.size()):
   var u=e.state.units[n]
   if int(u.side)!=0 or not e.alive(n) or e.artillery(n) or e.cavalry(n) or e.headquarters(n):continue
   if not u.get("command_ok",true) and not u.get("supply_ok",true):cuts.append({"id":u.id,"cell":u.cell.duplicate(),"strength":u.strength,"isolation_turns":u.isolation_turns,"morale":u.morale})
   if u.get("encircled",false):enclosed.append(u.id)
   if u.get("entrenched",false):
    var terrain=str(e.pack.map.tiles[e.unit_cell(u)]);digs_by_terrain[terrain]=int(digs_by_terrain.get(terrain,0))+1
  report.phases.append({"Niederwald_infantry":woodland_status(e),"French_double_cut_infantry":cuts,"French_enclosed_infantry":enclosed,"French_dug_terrain_after_phase":digs_by_terrain,"turn":turn,"side":side,"orders":orders,"rifle":rifle,"cannon":cannon,"rifle_losses":rifle_losses,"cannon_losses":cannon_losses,"losses":[e.losses(0),e.losses(1)],"prisoners":[e.prisoners(0),e.prisoners(1)],"remaining":remaining,"arrived":arrived,"living_French_guns":live_guns,"living_French_HQ":live_hq,"French_entrenched":dug,"French_infantry_entrenched":dug_infantry,"French_infantry_dug_before_end":infantry_dug_before_end,"objectives":e.state.objective_owners.duplicate(),"used_units":used.size(),"guns_start":start_guns,"woerth_start":start_town,"woerth_end":end_town,"major_start":start_major,"major_end":end_major,"guns_end":end_guns,"legal_fire_unused_at_end":inactive_with_fire,"choose_ms":chosen_ms,"phase_ms":Time.get_ticks_msec()-phase_clock})
  if side==1 and turn in [1,10,20]:
   var store=Store.new("user://full95_checkpoint.json",raw.sha256_text());var restored=Rules.new(pack)
   check(store.save_game(e) and store.load_game(restored),"full battle checkpoint save/load")
   check(JSON.parse_string(JSON.stringify(e.state))==JSON.parse_string(JSON.stringify(restored.state)),"checkpoint full state preserved")
   check(e.result_for(1)==restored.result_for(1),"checkpoint score preserved")
  report.checks=checks;report.failures=failures
  var saved_state=JSON.parse_string(JSON.stringify(e.state))
  var state_record={"report":report,"state":saved_state,"state_sha256":JSON.stringify(saved_state).sha256_text(),"french_relocation":french.relocation.duplicate(true),"prussian_relocation":prussian.relocation.duplicate(true)}
  var checkpoint_file=FileAccess.open(out+".checkpoint.json.tmp",FileAccess.WRITE);checkpoint_file.store_string(JSON.stringify(state_record));checkpoint_file.close()
  DirAccess.rename_absolute(out+".checkpoint.json.tmp",out+".checkpoint.json")
  save_report(report,out);print("FULL95 PHASE ",label," ",turn,"/",side," rifle=",rifle," gun=",cannon," losses=",report.phases[-1].losses," objectives=",e.state.objective_owners)
 report.complete=failures==0 and e.state.finished and report.phases.size()==40;report.finished=e.state.finished;report.elapsed_ms=0
 for phase in report.phases:report.elapsed_ms+=int(phase.phase_ms)
 report.last_session_elapsed_ms=Time.get_ticks_msec()-clock;report.result=e.result_for(1);report.history=e.state.battle_history
 check(report.complete,"complete chronological20turn40phase95unit battle")
 save_report(report,out);var f=FileAccess.open(out+".state.json",FileAccess.WRITE);f.store_string(JSON.stringify(e.state));f.close();print("FULL95 COMPLETE ",label," ",checks-failures,"/",checks);quit(1 if failures else 0)
