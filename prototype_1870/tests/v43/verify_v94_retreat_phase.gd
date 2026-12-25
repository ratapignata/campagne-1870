extends SceneTree
const Rules=preload("res://war_engine/core/engine.gd")
const AI=preload("res://war_engine/ai/tactical_ai.gd")
var checks=0
var failures=0
func check(ok: bool,label: String):
 checks+=1
 if not ok:failures+=1;printerr("FAIL: "+label)
func enact(e,a: Dictionary) -> bool:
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
func _initialize():
 var args=OS.get_cmdline_user_args();var checkpoint=JSON.parse_string(FileAccess.get_file_as_string(args[0]));var pack=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));var e=Rules.new(pack,checkpoint.state);e.normalize();e.refresh_intel()
 var ai=AI.new();ai.profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"));ai.relocation=checkpoint.french_relocation
 check(e.state.turn==4 and e.state.side==0 and e.validate(e.state),"own recorded full-scenario T4 starts natively valid")
 var result={"protocol":"Single French T4 phase replay from the own interrupted V94 chronological run, all95 units and native costs. Not a complete battle or human-game replay.","orders":[],"complete":false};var ended=false;var start=Time.get_ticks_msec()
 for step in range(250):
  var view=e.observation(0);var before=view.duplicate(true);var a=ai.choose(view);var n=e.unit_index(str(a.get("unit","")));var old=e.state.units[n].cell.duplicate() if n>=0 else [];var ap=int(e.state.units[n].ap) if n>=0 else -1
  check(view==before,"immutable recorded-phase observation")
  check(enact(e,a) and e.validate(e.state),"paid native order in recorded phase")
  result.orders.append({"action":a,"cell_before":old,"cell_after":e.state.units[n].cell.duplicate() if n>=0 else [],"AP_before":ap,"AP_after":int(e.state.units[n].ap) if n>=0 else -1})
  var log=FileAccess.open(args[1]+".progress.log",FileAccess.READ_WRITE if FileAccess.file_exists(args[1]+".progress.log") else FileAccess.WRITE);log.seek_end();log.store_line(str(step)+" "+JSON.stringify(result.orders[-1]));log.close()
  if a.kind=="end":ended=true;break
  if failures>0:break
 var moves=0;var reversals=0;var last=[]
 for row in result.orders:
  if row.action.get("unit","")!="fr_26" or row.action.kind!="move":continue
  moves+=1
  if not last.is_empty() and row.cell_before==last[1] and row.cell_after==last[0]:reversals+=1
  last=[row.cell_before,row.cell_after]
 check(ended,"recorded T4 phase completes below250 orders")
 check(reversals<=1 and moves<10,"cavalry fr26 no longer spends its activation alternating road hexes")
 result.complete=ended;result.moves_fr26=moves;result.reversals_fr26=reversals;result.checks=checks;result.failures=failures;result.seconds=float(Time.get_ticks_msec()-start)/1000.0
 var f=FileAccess.open(args[1],FileAccess.WRITE);f.store_string(JSON.stringify(result));f.close();print("V94 RECORDED RETREAT PHASE ",checks-failures,"/",checks);quit(1 if failures else 0)
