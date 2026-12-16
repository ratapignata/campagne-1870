extends SceneTree
const Rules=preload("res://war_engine/core/engine.gd")
const Store=preload("res://war_engine/platform/save_store.gd")
const AI=preload("res://war_engine/ai/tactical_ai.gd")

# Read-only compatibility probe for an external export supplied as argument.
# The copied Prussian turn is ended immediately; no human orders are invented.
func _initialize():
 var args=OS.get_cmdline_user_args()
 if args.size()<2:printerr("Expected input export and output audit paths");quit(1);return
 var raw=FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json");var original=FileAccess.get_sha256(args[0]);var e=Rules.new(JSON.parse_string(raw));var store=Store.new(args[0],raw.sha256_text())
 var loaded=store.load_game(e)
 if not loaded:printerr("Native save validation failed");quit(1);return
 var envelope=JSON.parse_string(FileAccess.get_file_as_string(args[0]));var snapshot=JSON.parse_string(envelope.payload).state
 var result={"loaded":loaded,"native_valid":e.validate(e.state),"full_state_preserved":JSON.parse_string(JSON.stringify(e.state))==snapshot,"version":ProjectSettings.get_setting("application/config/version"),"turn":e.state.turn,"side":e.state.side,"protection":e.french_fire_received_factor(),"battle_replayed":false,"assumption":"End the human Prussian turn now in memory, without any further human order."}
 if int(e.state.side)!=1 or e.state.finished:printerr("Probe expects an unfinished Prussian turn");quit(1);return
 e.end_side();result.copy_after_boundary_turn=e.state.turn
 var view=e.observation(0);var before=view.duplicate(true);var ai=AI.new();ai.profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"));var stamp=Time.get_ticks_msec();var action=ai.choose(view)
 result.first_AI_decision_ms=Time.get_ticks_msec()-stamp;result.observation_immutable=view==before;result.first_AI_action=action
 var n=e.unit_index(str(action.get("unit","")));var ok=false
 match action.kind:
  "end":e.end_side();ok=true
  "move":ok=e.move(n,action.path) in ["moved","capture","discovered"]
  "fire":ok=e.fire(n,e.unit_index(action.target)).status=="ok"
  "assault":ok=e.assault(n,e.unit_index(action.target)).status=="ok"
  "entrench":ok=e.entrench(n)
  "formation":ok=e.change_formation(n,action.formation)
  "deploy","limber":ok=e.toggle_deployment(n)
  "rally":ok=e.rally(n)
  "rest":ok=e.rest(n)
 result.native_order_valid=ok and e.validate(e.state);result.original_file_unchanged=FileAccess.get_sha256(args[0])==original
 var f=FileAccess.open(args[1],FileAccess.WRITE);f.store_string(JSON.stringify(result,"  "));f.close()
 var passed=result.native_valid and result.full_state_preserved and result.observation_immutable and result.native_order_valid and result.original_file_unchanged
 print("EXTERNAL SAVE COMPATIBILITY ",passed);quit(0 if passed else 1)
