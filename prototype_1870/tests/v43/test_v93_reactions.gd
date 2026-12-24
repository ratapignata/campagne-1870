extends SceneTree
const Rules=preload("res://war_engine/core/engine.gd")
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
 print("V93 REACTION RANGES ",checks-failures,"/",checks)
 quit(1 if failures else 0)
