extends "res://tests/v43/test_v93_defence.gd"
const Relay93=preload("res://war_engine/ai/french_relief_v93.gd")
func recorded():
 var e=Rules.new(data,JSON.parse_string(FileAccess.get_file_as_string("res://tests/v43/fixtures/v93_woerth_t5.json")));e.normalize();e.refresh_intel();return e
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var e=recorded();var goal=e.index(Vector2i(13,10));var old=e.unit_index('fr_9');var fresh=e.unit_index('fr_4')
 check(e.validate(e.state) and e.state.turn==5 and e.state.side==0 and e.unit_at(goal)==old,"native recorded T5 state has a real tired Woe garrison")
 var view=e.observation(0);var p=Planning.new(view.pack,view.state);var b=Hard93.new();b.profiles=profiles;var d=b.current_defence(p);var saved=p.state.duplicate(true);var occ=p.planning_occupants.duplicate();var pack=p.pack.duplicate(true)
 var zones=d.assault_zones.duplicate(true);var a=Relay93.choose(p,d)
 check(a.get("kind","")=="move" and a.unit=='fr_4' and a.path.size()==2 and a.get('v93_relief_stage',false),"blocked relief prepares a single bounded paid reserve step")
 if a.is_empty():print('V93 COORDINATED RELIEF ',checks-failures,'/',checks);quit(1);return
 check(p.state==saved and p.pack==pack and p.planning_occupants==occ,"joint relief forecast restores every planning cell, AP, fieldwork and occupancy")
 check(d.assault_zones==zones,"joint final-position assault forecasts do not pollute the native original-position cache")
 var brain=bot();var staged=false;var retired=false;var occupied=false;var loaded_once=false
 for step in range(160):
  if int(e.state.side)!=0:break
  view=e.observation(0);var before=view.duplicate(true);var live=e.state.duplicate(true);a=brain.choose(view)
  check(view==before and e.state==live,"actual relief controller only reads a sanitized observation")
  var n=e.unit_index(str(a.get('unit','')));var ap=int(e.state.units[n].ap) if n>=0 else 0;var from=e.unit_cell(e.state.units[n]) if n>=0 else -1
  check(dispatch(e,a) and e.validate(e.state),"relief preparation, retirement, occupation and other orders remain native and legal")
  if a.get('v93_relief_stage',false):
   staged=true;check(n==fresh and e.unit_cell(e.state.units[fresh])!=from and e.state.units[fresh].ap==ap-e.path_cost(a.path,fresh),"reserve really frees the corridor with its own paid one-step move")
   var store=Store.new('user://v93_relief_mid.json','v93');var copy=Rules.new(e.pack)
   check(store.save_game(e) and store.load_game(copy) and JSON.parse_string(JSON.stringify(e.state))==JSON.parse_string(JSON.stringify(copy.state)),"full native state roundtrips between the three coordinated moves")
   var expected=brain.choose(e.observation(0));var reconstructed=bot();check(expected==reconstructed.choose(copy.observation(0)),"relief recomputes the same next action after load without a mandatory saved plan")
   e=copy;brain=reconstructed;loaded_once=true
  if a.get('v93_coordinated_relief',false):
   retired=true;var reached=a.path.find(e.unit_cell(e.state.units[old]));var paid=e.path_cost(a.path.slice(0,reached+1),old) if reached>0 else -1
   check(n==old and paid>0 and e.state.units[old].ap==ap-paid and e.state.units[old].supply_ok and not e.state.units[old].encircled,"tired defender really retires along the paid supplied prefix, including native discovery stops")
  if a.get('v93_relief_occupy',false) and n==fresh:
   occupied=true;check(e.unit_at(goal)==fresh and e.state.units[fresh].ap==ap-e.path_cost(a.path,fresh),"fresh reserve actually occupies Woe and pays its approach")
   break
 check(staged and retired and occupied and loaded_once,"all three native stages and an intervening save/load really execute")
 check(e.unit_at(goal)==fresh and e.state.objective_owners.elsasshausen==0 and e.state.units[fresh].strength>e.state.units[old].strength,"the three paid stages leave the fresh Woe defender in place instead of the worn unit")
 # A reserve without the real staging/entry budget cannot borrow any AP.
 e=recorded()
 for n in range(e.state.units.size()):
  if n!=old and int(e.state.units[n].side)==0:e.state.units[n].ap=0;e.state.units[n].done=true
 e.state.units[fresh].ap=3;e.state.units[fresh].done=false
 view=e.observation(0);p=Planning.new(view.pack,view.state);d=b.current_defence(p);saved=p.state.duplicate(true);a=Relay93.choose(p,d)
 check(a.is_empty() and p.state==saved,"insufficient reserve AP produces no free swap or partial invented relief")
 print('V93 COORDINATED RELIEF ',checks-failures,'/',checks);quit(1 if failures else 0)
