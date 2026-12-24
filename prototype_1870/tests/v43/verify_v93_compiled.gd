extends SceneTree
const AI=preload("res://war_engine/ai/tactical_ai.gd")
const Rules=preload("res://war_engine/core/engine.gd")
const Store=preload("res://war_engine/platform/save_store.gd")
var checks=0
var failures=0
var source: Dictionary
func check(ok: bool,label: String):
 checks+=1
 if not ok:failures+=1;printerr("FAIL: "+label)
func sample(weapon: String,d: int):
 var p=source.duplicate(true);p.rules.support.enabled=false;p.rules.fog.enabled=false;p.map.tiles.fill("plain");p.map.elevations.fill(0);p.map.river_edges=[];p.units=[]
 for id in (["fr_9","art_pr_Schmidt0"] if weapon=="chassepot" else ["art_fr_Ducrot0","art_pr_Schmidt0"]):
  for u in source.units:
   if u.id==id:p.units.append(u.duplicate(true))
 p.units[0].cell=[10,5];p.units[1].cell=[10,5+d]
 for u in p.units:u.arrival_turn=1
 var e=Rules.new(p);e.new_game(1,"hard");e.state.side=1;e.state.seed=918536
 for u in e.state.units:u.deployed=bool(e.pack.weapons[u.weapon].get("requires_deployment",false))
 e.state.units[0].ap=0;e.state.units[0].done=true
 return e
func _initialize():
 source=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"))
 for row in [["chassepot",3,true],["chassepot",4,true],["chassepot",5,false],["french_rifled",6,true],["french_rifled",7,false]]:
  var e=sample(row[0],row[1]);var before=e.state.duplicate(true)
  check(e.distance(e.unit_cell(e.state.units[0]),e.unit_cell(e.state.units[1]))==row[1],"native distance "+str(row))
  check((e.reaction_status(0,1)=="ok")==row[2],"reaction status "+str(row))
  check(e.state==before,"read-only status "+str(row))
  var result=e.fire(1,0)
  check(result.status=="ok" and bool(result.event.reaction)==row[2],"actual enemy gun volley "+str(row))
  check(e.state.units[0].ap==0,"defensive reply consumes no AP "+str(row))
  if row[2]:
   check(result.event.return_loss>0 and e.state.units[0].reactions==0,"actual reply and reaction consumed "+str(row))
   var second=e.fire(1,0)
   check(second.status=="ok" and not second.event.reaction,"second enemy volley has no second reply "+str(row))
 var e=sample("french_rifled",6);e.state.units[0].deployed=false
 check(e.reaction_status(0,1)=="limbered","limbered French gun has no reply")
 e=sample("french_rifled",6);e.pack.map.tiles[e.index(Vector2i(10,8))]="forest"
 check(e.reaction_status(0,1)=="blocked_cover","intermediate forest blocks gun reply")
 e=sample("chassepot",3);e.state.units[0].morale="routed"
 check(e.reaction_status(0,1)=="routed","routed infantry has no reply")
 # Real current controller and native escape outside the old radius.
 var pack=source.duplicate(true);pack.map.tiles.fill("plain");pack.map.elevations.fill(0);pack.map.river_edges=[];pack.rules.fog.enabled=false;pack.units=[]
 var ids=["fr_19","fr_16","qg_fr_Lartigue","pru_36","pru_37"];var cells=[[28,10],[22,6],[21,7],[26,8],[26,10]]
 for id in ids:
  for u in source.units:
   if u.id==id:pack.units.append(u.duplicate(true))
 for n in range(ids.size()):pack.units[n].cell=cells[n];pack.units[n].arrival_turn=1
 e=Rules.new(pack);e.new_game(1,"hard");e.state.side=0;e.state.seed=918536;e.state.ai_style=1;e.refresh_support(false);e.refresh_intel()
 var ai=AI.new();ai.profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var view=e.observation(0,[3,4]);var original=view.duplicate(true);var action=ai.choose(view)
 check(action.get("v93_anticipatory_retreat",false) and action.unit=="fr_19" and view==original,"compiled global retreat before Morsbronn pocket")
 var ap=int(e.state.units[0].ap);var cost=e.path_cost(action.path,0) if action.has("path") else -1
 check(action.kind=="move" and e.move(0,action.path) in ["moved","capture","discovered"] and e.state.units[0].ap==ap-cost and not e.state.units[0].encircled and e.validate(e.state),"compiled escape pays native AP and restores the line")
 check(ProjectSettings.get_setting("application/config/version")=="0.8.93" and int(ProjectSettings.get_setting("application/config/android_version_code"))==42,"compiled V93 metadata")
 check(is_equal_approx(e.french_fire_received_factor(),.75),"compiled Hard protection25%")
 e.state.ai_difficulty="medium";check(is_equal_approx(e.french_fire_received_factor(),.85),"compiled Normal protection15%")
 # Own recorded T5 case: all three real paid relief stages in compiled code.
 var args=OS.get_cmdline_user_args();var fixture_path=args[1] if args.size()>1 else "res://tests/v43/fixtures/v93_woerth_t5.json"
 var native_state=JSON.parse_string(FileAccess.get_file_as_string(fixture_path))
 if not native_state is Dictionary:printerr("Expected the own recorded V93 T5 fixture as second argument");quit(1);return
 e=Rules.new(source,native_state);e.normalize();e.refresh_intel()
 ai=AI.new();ai.profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var old=e.unit_index("fr_9");var fresh=e.unit_index("fr_4");var goal=e.index(Vector2i(13,10));var stage=false;var retired=false;var occupied=false;var paid=true;var restored=false
 for step in range(16):
  var seen=e.observation(0);var untouched=seen.duplicate(true);var a=ai.choose(seen);var n=e.unit_index(str(a.get("unit","")));var old_ap=int(e.state.units[n].ap) if n>=0 else 0
  paid=paid and seen==untouched and enact(e,a) and e.validate(e.state)
  if a.get("v93_relief_stage",false):
   stage=true;paid=paid and n==fresh and e.state.units[n].ap==old_ap-e.path_cost(a.path,n)
   var store=Store.new("user://native_v93_relief.json","native93");var copy=Rules.new(source)
   restored=store.save_game(e) and store.load_game(copy) and JSON.parse_string(JSON.stringify(e.state))==JSON.parse_string(JSON.stringify(copy.state))
   e=copy;ai=AI.new();ai.profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
  if a.get("v93_coordinated_relief",false):retired=true
  if a.get("v93_relief_occupy",false) and n==fresh:occupied=true;break
  if not paid or a.kind=="end":break
 check(paid,"compiled joint relief keeps the observed input and pays every native order")
 check(stage and retired and occupied,"compiled reserve clearance, tired retirement and fresh occupation really execute")
 check(restored,"compiled full save/load recovers the intermediate joint-relief board")
 check(e.unit_at(goal)==fresh and e.state.units[fresh].strength>e.state.units[old].strength and e.state.units[fresh].command_ok and e.state.units[fresh].supply_ok and not e.state.units[fresh].encircled,"compiled fresh garrison is present with real liaisons and no free men")
 var compiled={}
 for folder in ["res://war_engine/ai","res://war_engine/core"]:
  for file in DirAccess.get_files_at(folder):
   if file.ends_with(".gdc"):compiled[(folder+"/"+file).trim_prefix("res://")]=FileAccess.get_sha256(folder+"/"+file)
 var record={"checks":checks,"failures":failures,"compiled_scripts":compiled,"version":ProjectSettings.get_setting("application/config/version")}
 var f=FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE);f.store_string(JSON.stringify(record));f.close()
 print("COMPILED V93 ",checks-failures,"/",checks);quit(1 if failures else 0)

func enact(e,a: Dictionary) -> bool:
 var n=e.unit_index(str(a.get("unit","")))
 match a.kind:
  "move":return e.move(n,a.path) in ["moved","capture","discovered"]
  "fire":return e.fire(n,e.unit_index(a.target)).status=="ok"
  "assault":return e.assault(n,e.unit_index(a.target)).status=="ok"
  "formation":return e.change_formation(n,a.formation)
  "rally":return e.rally(n)
  "rest":return e.rest(n)
  "entrench":return e.entrench(n)
  "deploy","limber":return e.toggle_deployment(n)
 return false
