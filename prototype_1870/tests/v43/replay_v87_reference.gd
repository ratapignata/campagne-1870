extends SceneTree
const Rules=preload("res://war_engine/core/engine.gd")
const AI=preload("res://war_engine/ai/tactical_ai.gd")
const Planning=preload("res://war_engine/ai/planning_engine.gd")
const Store=preload("res://war_engine/platform/save_store.gd")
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
func save_report(report: Dictionary,out: String):
 report.checks=checks;report.failures=failures
 var f=FileAccess.open(out,FileAccess.WRITE);f.store_string(JSON.stringify(report));f.close()
func snapshot(e) -> Dictionary:
 var count=0;var forest=0;var village=0
 for n in range(e.state.units.size()):
  var u=e.state.units[n]
  if int(u.side)!=0 or not e.alive(n) or not u.get("entrenched",false) or e.artillery(n) or e.cavalry(n) or e.headquarters(n):continue
  count+=1
  var terrain=str(e.pack.map.tiles[e.unit_cell(u)])
  if terrain=="forest":forest+=1
  if terrain=="village":village+=1
 return {"total":count,"forest":forest,"village":village}
func _initialize():
 var args=OS.get_cmdline_user_args();var r=JSON.parse_string(FileAccess.get_file_as_string(args[0]));var out=args[1]
 var raw=FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json");var pack=JSON.parse_string(raw);var e=Rules.new(pack)
 e.new_game(1,"hard");e.state.seed=int(r.seed);e.state.ai_style=int(r.style)
 check(JSON.stringify(e.state).sha256_text()==r.starting_hash,"same original state")
 var phases=[];var dig_terrains={};var gun_moves_with_native_fire=0
 for entry in r.actions:
  var a=entry.action;check(int(entry.turn)==int(e.state.turn) and int(entry.side)==int(e.state.side),"same chronology")
  var n=e.unit_index(str(a.get("unit","")))
  if int(entry.side)==0 and a.kind=="entrench" and n>=0 and not e.artillery(n) and not e.cavalry(n) and not e.headquarters(n):
   var terrain=str(e.pack.map.tiles[e.unit_cell(e.state.units[n])]);dig_terrains[terrain]=int(dig_terrains.get(terrain,0))+1
  if int(entry.side)==0 and a.kind in ["move","limber"] and n>=0 and e.artillery(n):
   for j in range(e.state.units.size()):
    if e.fire_status(n,j)=="ok":gun_moves_with_native_fire+=1;break
  if a.kind=="end" and int(entry.side)==0:phases.append({"turn":int(entry.turn),"infantry_dug_before_end":snapshot(e)})
  check(dispatch(e,a) and e.validate(e.state),"replayed native order")
  if a.kind=="end" and int(entry.side)==1 and int(entry.turn) in [1,10,20]:
   var store=Store.new("user://replay_checkpoint.json",raw.sha256_text());var restored=Rules.new(pack)
   check(store.save_game(e) and store.load_game(restored),"same checkpoint")
  if failures>0:break
 check(e.state.finished and int(e.state.turn)==20,"recorded full timeline finishes")
 var f=FileAccess.open(out,FileAccess.WRITE);f.store_string(JSON.stringify({"checks":checks,"failures":failures,"phases":phases,"infantry_entrench_terrains":dig_terrains,"gun_move_orders_with_native_fire_at_start":gun_moves_with_native_fire,"recorded_order_replay_only":true,"new_AI_decisions":false,"result":e.result_for(1)},"\t"));f.close()
 f=FileAccess.open(out+".state.json",FileAccess.WRITE);f.store_string(JSON.stringify(e.state));f.close();print("RECORDED ORDER REPLAY ",checks-failures,"/",checks);quit(1 if failures else 0)
