extends "res://tests/v43/test_v942_niederwald.gd"
const Hard95=preload("res://war_engine/ai/french_hard_v95.gd")
const Fire95=preload("res://war_engine/ai/french_fire_v95.gd")

func shot95():
 var e=eastern942();var ids=["fr_16","fr_17","qg_fr_Lartigue","fr_7","fr_9","fr_14","pru_36"]
 e.pack.units=e.pack.units.filter(func(u):return str(u.id) in ids)
 e.state.units=e.state.units.filter(func(u):return str(u.id) in ids)
 e=Rules.new(e.pack,e.state);var n=e.unit_index("fr_16");var j=e.unit_index("pru_36")
 e.state.units[n].formation="line";e.state.units[j].cell=[26,6]
 e.refresh_support(false);e.refresh_intel();return e
func planning95(e):
 var view=observed(e);var p=Planning.new(view.pack,view.state);var b=Hard95.new();b.profiles=profiles;b.settings=profiles.hard
 return {"e":p,"b":b,"d":b.current_defence(p)}
func phase95(e,brain) -> Dictionary:
 var count=0;var ended=false;var actions=[]
 for step in range(60):
  var view=observed(e);var before=view.duplicate(true);var a=brain.choose(view);actions.append(a.duplicate(true))
  if a.kind=="fire":count+=1
  check(view==before and dispatch(e,a) and e.validate(e.state),"paired phase uses native orders and immutable observations")
  if a.kind=="end":ended=true;break
 check(ended,"paired firing phase completes without a loop")
 return {"shots":count,"actions":actions}
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles_v75.json"))
 var e=shot95();var n=e.unit_index("fr_16");var j=e.unit_index("pru_36");var p=planning95(e);var before=p.e.state.duplicate(true);var pack=p.e.pack.duplicate(true);var occ=p.e.planning_occupants.duplicate()
 check(e.validate(e.state) and e.fire_status(n,j)=="ok" and e.distance(e.unit_cell(e.state.units[n]),e.unit_cell(e.state.units[j]))==4,"native safe eastern four-hex volley exists before optional wooded staging")
 var action=Fire95.ready(p.e,p.d,p.b,p.b.woodland94)
 check(action.get("kind","")=="fire" and action.unit=="fr_16" and action.get("v95_stationary_fire",false),"ready volley is preferred to optional travel")
 check(p.e.state==before and p.e.pack==pack and p.e.planning_occupants==occ,"ready-shot selection restores every hypothetical done, weapon and occupancy field")
 var old=Hard942.new();old.profiles=profiles;var old_action=old.choose(observed(e));var ai=bot();action=ai.choose(observed(e))
 print("PAIRED FIRST ",old_action," -> ",action)
 check(ai.french_hard_brain is Hard95 and action.kind=="fire" and action.unit=="fr_16","production dispatcher uses V95 firing policy")
 var start=e.state.units[n].cell.duplicate()
 for k in range(2):
  action=ai.choose(observed(e));var ap=int(e.state.units[n].ap)
  check(action.kind=="fire" and dispatch(e,action) and e.state.units[n].ap==ap-int(e.weapon(n).ap) and e.state.units[n].cell==start,"each stationary Chassepot shot pays its existing two PA: "+str(k))
 check(e.state.units[n].ap==0,"two volleys do not grant any extra PA")
 var baseline=phase95(shot95(),old);var candidate=phase95(shot95(),bot())
 print("PAIRED SHOTS ",baseline.shots," -> ",candidate.shots)
 check(candidate.shots>=baseline.shots and candidate.shots==2,"matched whole phase preserves or increases real native rifle volleys")
 e=battery87();n=0;p=planning95(e);before=p.e.state.duplicate(true);occ=p.e.planning_occupants.duplicate();action=Fire95.ready(p.e,p.d,p.b,p.b.woodland94)
 check(action.kind=="fire" and action.unit=="art_fr_Pellé0" and p.e.state==before and p.e.planning_occupants==occ,"productive safe gun receives a real shot without hypothetical state changes")
 ai=bot();action=ai.choose(observed(e));check(action.kind=="fire" and dispatch(e,action) and e.state.units[0].ap==4,"native French cannon still pays exactly three PA")
 p=planning95(e);var reach=p.e.reach(0,true);var dest=-1
 for at in reach.costs:
  if at!=p.e.unit_cell(p.e.state.units[0]) and p.e.unit_at(at)<0:dest=at;break
 action={"kind":"limber","unit":p.e.state.units[0].id,"path":[p.e.unit_cell(p.e.state.units[0]),dest]}
 before=p.e.state.duplicate(true);occ=p.e.planning_occupants.duplicate()
 check(not Fire95.permits_gun_travel(p.e,p.d,0,action) and p.e.state==before and p.e.planning_occupants==occ,"safe productive battery retains its lane after spending firing PA")
 # A currently endangered gun retains the inherited emergency withdrawal.
 e=small(["art_fr_Pellé0","fr_7","qg_fr_Pellé","pru_36"],[[10,5],[9,4],[9,2],[10,7]]);e.state.units[0].deployed=true;p=planning95(e)
 check(p.d.battery_exposed(p.e,0,p.e.unit_cell(p.e.state.units[0])),"explicit enemy can reach and assault the battery under native rules")
 action={"kind":"limber","unit":p.e.state.units[0].id,"path":[p.e.unit_cell(p.e.state.units[0]),p.e.index(Vector2i(8,3))]}
 check(Fire95.permits_gun_travel(p.e,p.d,0,action),"firing preference never blocks urgent gun escape to a silent shelter")
 check(not Fire95.safe_station(p.e,p.d,0,p.b.woodland94),"endangered gun is excluded from early voluntary fire")
 e=shot95();p=planning95(e);n=p.e.unit_index("fr_16");p.d.battery_screens[n]=p.e.index(Vector2i(21,5))
 check(not Fire95.safe_station(p.e,p.d,n,p.b.woodland94),"essential infantry escort retains its movement budget before firing")
 e=shot95();n=e.unit_index("fr_16");e.state.ai_difficulty="medium";var view=observed(e);var normal=load("res://war_engine/ai/v75_normal_ai.gd").new();normal.profiles=profiles
 check(bot().choose(view)==normal.choose(view) and is_equal_approx(e.french_fire_received_factor(),.85),"Normal decisions and fifteen-percent protection remain frozen")
 e.state.ai_difficulty="hard";check(is_equal_approx(e.french_fire_received_factor(),.75),"Hard protection remains twenty-five percent")
 e=shot95();var store=Store.new("user://v95_ready.json","v95");var restored=Rules.new(e.pack)
 check(store.save_game(e) and store.load_game(restored) and JSON.parse_string(JSON.stringify(e.state))==JSON.parse_string(JSON.stringify(restored.state)),"full saved state roundtrips without a new required field")
 check(bot().choose(observed(e))==bot().choose(observed(restored)),"same ready-shot decision reconstructs after loading")
 view=observed(e);view.state.units=view.state.units.filter(func(u):return int(u.side)==0);view.pack.units=view.state.units.duplicate(true);before=view.duplicate(true);action=bot().choose(view)
 check(action.kind not in ["fire","assault"] and view==before,"no unseen target is invented by the firing preference")
 e=small(["art_fr_Pellé0","fr_7","qg_fr_Pellé","pru_36"],[[10,2],[11,4],[9,2],[10,10]]);p=planning95(e)
 var dest95=p.e.index(Vector2i(10,4));action={"kind":"move","unit":"art_fr_Pellé0","path":[p.e.index(Vector2i(10,2)),p.e.index(Vector2i(10,3)),dest95]}
 before=p.e.state.duplicate(true);occ=p.e.planning_occupants.duplicate();pack=p.e.pack.duplicate(true)
 check(Fire95.Lanes.lane(p.e,0)==0.0,"silent gun has no future shot from its current post")
 check(Fire95.permits_gun_travel(p.e,p.d,0,action),"silent gun may reach a screened productive position at native range")
 check(p.e.state==before and p.e.pack==pack and p.e.planning_occupants==occ,"productive-destination forecast restores deployment, PA, fieldworks, pack and occupancy")
 var move_ap95=int(e.state.units[0].ap);var move_cost95=e.path_cost(action.path,0)
 check(dispatch(e,action) and e.state.units[0].ap==move_ap95-move_cost95 and e.validate(e.state),"approved repositioning is a real paid native gun move")
 print("V95 SUSTAINED FRENCH FIRE ",checks-failures,"/",checks);quit(1 if failures else 0)
