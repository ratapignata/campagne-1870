extends SceneTree
const Rules=preload("res://war_engine/core/engine.gd")
const AI=preload("res://war_engine/ai/tactical_ai.gd")
var checks=0
var failures=0
func check(ok: bool,label: String):
 checks+=1
 if not ok:failures+=1;printerr("FAIL ",label)
func _initialize():
 var args=OS.get_cmdline_user_args();var pack=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));var source=pack.units.duplicate(true);pack.units=[];pack.rules.fog.enabled=false;pack.map.tiles.fill("plain");pack.map.elevations.fill(0);pack.map.river_edges=[]
 var ids=["fr_29","art_pr_Schachtmeyer0","qg_fr_Lartigue","pru_36","pru_37"];var cells=[[23,8],[23,9],[19,3],[25,5],[27,9]]
 for id in ids:
  for u in source:
   if u.id==id:pack.units.append(u.duplicate(true))
 for k in range(ids.size()):pack.units[k].cell=cells[k];pack.units[k].arrival_turn=1
 var e=Rules.new(pack);e.new_game(1,"hard");e.state.side=0;e.state.seed=918536;e.state.ai_style=1;e.state.units[2].done=true;e.pack.map.tiles[e.index(Vector2i(21,7))]="forest"
 for n in range(e.state.units.size()):e.state.units[n].formation="none" if e.cavalry(n) or e.artillery(n) else "line"
 e.refresh_support(false);e.refresh_intel();check(e.validate(e.state),"native fixture valid")
 var view=e.observation(0,[1,3,4]);var before=view.duplicate(true);var ai=AI.new();ai.profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"));var a=ai.choose(view)
 check(view==before,"compiled decision preserves observation");check(a.kind=="move" and a.get("v911_safe_withdrawal",false),"compiled guard refuses charge and really selects paid withdrawal")
 if a.kind=="move":
  var cost=e.path_cost(a.path,0);var ap=e.state.units[0].ap;check(e.move(0,a.path) in ["moved","capture","discovered"] and e.state.units[0].ap==ap-cost and e.validate(e.state),"compiled retreat pays exact native AP")
 check(ProjectSettings.get_setting("application/config/version")=="0.8.92" and int(ProjectSettings.get_setting("application/config/android_version_code"))==41,"compiled build metadata")
 # Exercise the improving covered withdrawal in the compiled policy too.
 ids=["fr_15","fr_17","qg_fr_Raoult","pru_37","pru_38"];cells=[[18,6],[15,5],[15,3],[19,5],[18,4]];pack.units=[]
 for id in ids:
  for u in source:
   if u.id==id:pack.units.append(u.duplicate(true))
 for k in range(ids.size()):pack.units[k].cell=cells[k];pack.units[k].arrival_turn=1
 e=Rules.new(pack);e.new_game(1,"hard");e.state.side=0;e.state.seed=918536;e.state.ai_style=1
 for n in range(e.state.units.size()):
  e.state.units[n].formation="line"
  if n>0 and int(e.state.units[n].side)==0:e.state.units[n].done=true
 for xy in [[18,6],[17,5],[16,5]]:e.pack.map.tiles[e.index(Vector2i(xy[0],xy[1]))]="forest"
 e.refresh_support(false);e.refresh_intel();ai=AI.new();ai.profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"));var escape=ai.choose(e.observation(0,[3,4]))
 if escape.kind=="fire":e.fire(e.unit_index(escape.unit),e.unit_index(escape.target));escape=ai.choose(e.observation(0,[3,4]))
 var legal_escape=escape.kind=="move" and escape.get("v911_existing_withdrawal",false)
 if legal_escape:legal_escape=e.move(e.unit_index(escape.unit),escape.path) in ["moved","capture","discovered"] and e.validate(e.state)
 check(legal_escape,"compiled guard retains the native improving covered second-line withdrawal")
 # With no second covered hex, a risk-reducing plain escape is still vital.
 e=Rules.new(pack);e.new_game(1,"hard");e.state.side=0;e.state.seed=918536;e.state.ai_style=1
 for n in range(e.state.units.size()):
  e.state.units[n].formation="line"
  if n>0 and int(e.state.units[n].side)==0:e.state.units[n].done=true
 e.pack.map.tiles[e.index(Vector2i(18,6))]="forest";e.refresh_support(false);e.refresh_intel();ai=AI.new();ai.profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"));escape=ai.choose(e.observation(0,[3,4]))
 if escape.kind=="fire":e.fire(e.unit_index(escape.unit),e.unit_index(escape.target));escape=ai.choose(e.observation(0,[3,4]))
 legal_escape=escape.kind=="move" and escape.get("v911_existing_withdrawal",false)
 if legal_escape:legal_escape=e.move(e.unit_index(escape.unit),escape.path) in ["moved","capture","discovered"] and e.validate(e.state)
 check(legal_escape,"compiled guard allows the improving emergency escape under residual pressure")
 # Paid attack then extraction, outside the V91.1 five-hex radius.
 ids=["fr_30","art_pr_Gersdorff0","art_pr_Schachtmeyer0","qg_fr_Lartigue"];cells=[[24,8],[25,7],[23,6],[19,3]];pack.units=[]
 for id in ids:
  for u in source:
   if u.id==id:pack.units.append(u.duplicate(true))
 for k in range(ids.size()):pack.units[k].cell=cells[k];pack.units[k].arrival_turn=1
 e=Rules.new(pack);e.new_game(1,"hard");e.state.side=0;e.state.seed=918536;e.state.ai_style=1
 for n in range(e.state.units.size()):e.state.units[n].formation="none" if e.cavalry(n) or e.artillery(n) else "line"
 for n in [1,2]:e.state.units[n].deployed=true
 e.refresh_support(false);e.refresh_intel();ai=AI.new();ai.profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var charge=ai.choose(e.observation(0,[1,2]));var paid_charge=charge.kind=="assault" and charge.target=="art_pr_Gersdorff0"
 if paid_charge:paid_charge=e.assault(0,1).status=="ok" and int(e.state.units[0].ap)==8
 check(paid_charge,"compiled global sortie assessment retains a charge with a paid extraction")
 var extraction=ai.choose(e.observation(0,[1,2]));var paid_extract=extraction.kind=="move" and extraction.get("v92_cavalry_extract",false)
 if paid_extract:
  var old_ap=int(e.state.units[0].ap);var cost=e.path_cost(extraction.path,0);paid_extract=e.move(0,extraction.path) in ["moved","capture","discovered"] and int(e.state.units[0].ap)==old_ap-cost and e.validate(e.state)
 check(paid_extract,"compiled cavalry actually escapes subsequent volleys using only its remaining native AP")
 # Compiled strategic holding: no repeated unsafe sortie or real PA loss.
 ids=["fr_29","art_pr_Schachtmeyer0","qg_fr_Lartigue","pru_36","pru_37"];cells=[[23,8],[23,9],[19,3],[25,5],[27,9]];pack.units=[];pack.map.tiles.fill("plain")
 for id in ids:
  for u in source:
   if u.id==id:pack.units.append(u.duplicate(true))
 for k in range(ids.size()):pack.units[k].cell=cells[k];pack.units[k].arrival_turn=1
 e=Rules.new(pack);e.new_game(1,"hard");e.state.side=0;e.state.seed=918536;e.state.ai_style=1;e.state.units[2].done=true
 for n in range(e.state.units.size()):e.state.units[n].formation="none" if e.cavalry(n) or e.artillery(n) else "line"
 e.refresh_support(false);e.refresh_intel();ai=AI.new();ai.profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 view=e.observation(0,[1,3,4]);before=view.duplicate(true);var held=ai.choose(view)
 check(held.kind=="end" and ai.french_hard_brain.held_sorties.has("fr_29") and view==before,"compiled controller naturally holds an unsafe sortie without mutating its view")
 var held_record=ai.french_hard_brain.held_sorties.duplicate(true);held=ai.choose(view)
 check(held.kind=="end" and ai.french_hard_brain.held_sorties==held_record and int(e.state.units[0].ap)==16 and not e.state.units[0].done,"compiled held decision preserves native AP/done and avoids repeating unchanged policy")
 var old_enemy=ai.french_hard_brain.held_enemy;e.state.units[1].deployed=true;view=e.observation(0,[1,3,4]);before=view.duplicate(true);ai.choose(view)
 check(ai.french_hard_brain.held_enemy!=old_enemy and view==before,"compiled holding memory reopens on changed observed threats")
 # Supported infantry must not be evaluated as an isolated regiment.
 ids=["fr_15","fr_14","fr_13","fr_12","qg_fr_Raoult","qg_fr_Pellé","pru_36","pru_37"];cells=[[18,7],[17,6],[18,6],[17,7],[15,3],[16,3],[21,5],[22,6]];pack.units=[];pack.map.tiles.fill("plain")
 for id in ids:
  for u in source:
   if u.id==id:pack.units.append(u.duplicate(true))
 for k in range(ids.size()):pack.units[k].cell=cells[k];pack.units[k].arrival_turn=1
 e=Rules.new(pack);e.new_game(1,"hard");e.state.side=0;e.state.seed=918536;e.state.ai_style=1
 for n in range(e.state.units.size()):
  e.state.units[n].formation="line"
  if int(e.state.units[n].side)==0:e.state.units[n].done=n!=0
 for n in range(4):e.pack.map.tiles[e.unit_cell(e.state.units[n])]="forest"
 e.refresh_support(false);e.refresh_intel();ai=AI.new();ai.profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 view=e.observation(0,[6,7]);before=view.duplicate(true);var defend=ai.choose(view);var native_plan=load("res://war_engine/ai/planning_engine.gd").new(view.pack,view.state);var native_def=ai.french_hard_brain.current_defence(native_plan)
 check(e.validate(e.state) and not native_def.needs_withdrawal(native_plan,0,native_plan.unit_cell(native_plan.state.units[0])) and not ai.french_hard_brain.Groups92.warned(native_plan,native_def,0),"compiled warning counts nearby native defending regiments")
 check(defend.kind in ["fire","entrench"] and defend.unit=="fr_15" and view==before,"compiled collective line holds and contributes instead of retreating prematurely")
 var defend_paid=false
 if defend.kind=="fire":defend_paid=e.fire(0,e.unit_index(defend.target)).status=="ok"
 elif defend.kind=="entrench":defend_paid=e.entrench(0)
 check(defend_paid and int(e.state.units[0].ap)==8 and e.state.units[0].cell==[18,7] and e.validate(e.state),"compiled supported defence pays two native PA and retains the forest line")
 var compiled={}
 for folder in ["res://war_engine/ai","res://war_engine/core"]:
  for file in DirAccess.get_files_at(folder):
   if file.ends_with(".gdc"):compiled[(folder+"/"+file).trim_prefix("res://")]=FileAccess.get_sha256(folder+"/"+file)
 var record={"checks":checks,"failures":failures,"compiled_scripts":compiled,"action":a,"emergency_action":escape,"version":ProjectSettings.get_setting("application/config/version")}
 var f=FileAccess.open(args[0],FileAccess.WRITE);f.store_string(JSON.stringify(record));f.close();print("COMPILED V92 SAFETY ",checks-failures,"/",checks);quit(1 if failures else 0)
