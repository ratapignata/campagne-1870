extends "res://tests/v43/test_v93_defence.gd"
const Hard94=preload("res://war_engine/ai/french_hard_v94.gd")
const Woods94=preload("res://war_engine/ai/french_woodland_v94.gd")
const Routes94=preload("res://war_engine/ai/french_corridor_v94.gd")

func forest94(gun: Array=[21,6],foe: Array=[24,10]):
 var e=small(["fr_18","fr_17","qg_fr_Lartigue","art_pr_Schachtmeyer0","pru_36"],[[18,6],[17,8],[16,5],gun,foe])
 for c in [[18,6],[18,7],[18,8],[17,7],[17,8],[19,7],[19,8]]:e.pack.map.tiles[e.index(Vector2i(c[0],c[1]))]="forest"
 for n in [1,2]:e.state.units[n].done=true
 e.state.units[3].deployed=true;e.refresh_support(false);e.refresh_intel();return e

func plan94(e):
 var view=observed(e);var p=Planning.new(view.pack,view.state);var b=Hard94.new();b.profiles=profiles;b.settings=profiles.hard
 var d=b.current_defence(p);return {"e":p,"b":b,"d":d,"wood":b.woodland94}

func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var e=forest94();var p=plan94(e);var before=p.e.state.duplicate(true);var pack=p.e.pack.duplicate(true);var occ=p.e.planning_occupants.duplicate()
 check(e.validate(e.state) and p.wood.cells.size()==7,"explicit seven-hex Niederwald test wood is natively valid")
 check(Woods94.gun_exposure(p.e,p.d,0,p.e.unit_cell(p.e.state.units[0]),p.wood)>0,"observed deployed Krupp has a native line to the outer forest hex")
 var hidden=p.e.index(Vector2i(18,8))
 check(Woods94.gun_exposure(p.e,p.d,0,hidden,p.wood)==0,"interior forest blocks that same cannon geometrically")
 check(p.e.state==before and p.e.pack==pack and p.e.planning_occupants==occ,"exposure forecast restores every state, weapon and occupancy field")
 var order=Woods94.reposition(p.e,p.d,p.wood,0)
 check(order.get("kind","")=="move" and p.wood.cells.has(int(order.path[-1])),"endangered woodland unit receives a paid move inside the same wood")
 if order.get("kind","")!="move":quit(1);return
 check(Woods94.gun_exposure(p.e,p.d,0,int(order.path[-1]),p.wood)==0,"chosen forest destination is masked from the observed cannon")
 var brain=bot();var view=observed(e);before=view.duplicate(true);order=brain.choose(view)
 check(brain.french_hard_brain is Hard94 and order.get("v94_wood_cover",false) and view==before,"production dispatcher chooses covered woodland relocation on an immutable observation")
 if order.get("kind","")!="move":quit(1);return
 var ap=int(e.state.units[0].ap);var cost=e.path_cost(order.path,0)
 check(dispatch(e,order) and e.state.units[0].ap==ap-cost and e.validate(e.state),"forest relocation pays actual native terrain costs")
 check(e.state.units[0].supply_ok and e.state.units[0].command_ok and not e.state.units[0].encircled,"actual destination retains both networks and an exit")
 var enemy=Rules.new(e.pack,e.state);enemy.state.side=1;enemy.state.units[3].done=false;enemy.state.units[3].ap=enemy.max_ap(3)
 check(enemy.fire_status(3,0)=="blocked_cover","the real native cannon, with full PA, cannot fire through the intervening forest")
 if e.state.units[0].ap<int(e.pack.rules.entrenchment.ap):
  e.end_side();e.end_side()
  for n in [1,2]:e.state.units[n].done=true
 order=brain.choose(observed(e));check(order.kind=="entrench" and order.unit=="fr_18" and dispatch(e,order) and e.state.units[0].entrenched,"masked woodland position pays entrenchment on the first affordable native activation")
 e=forest94([21,9],[19,5]);p=plan94(e)
 check(Woods94.gun_exposure(p.e,p.d,0,p.e.unit_cell(p.e.state.units[0]),p.wood)==0 and not p.b.Plan79.Fire.targets(p.e,0).is_empty(),"masked forest position still has a legal rifle target outside the wood")
 brain=bot();order=brain.choose(observed(e));check(order.kind=="entrench" and dispatch(e,order) and e.state.units[0].ap==8,"woodland infantry digs for two native PA before optional travel")
 order=brain.choose(observed(e));check(order.kind=="fire" and dispatch(e,order) and e.state.units[0].ap==0 and e.state.units[0].entrenched,"remaining two PA pay a real volley from the trench")
 e.end_side();e.end_side()
 for n in [1,2]:e.state.units[n].done=true
 for k in range(2):
  order=brain.choose(observed(e));check(order.kind=="fire" and order.unit=="fr_18" and dispatch(e,order),"prepared woodland fires both actual volleys next activation "+str(k))
 check(e.state.units[0].cell==[18,6] and e.state.units[0].entrenched,"repeated fire retains the woodland position and fieldworks")
 p=plan94(e);var departure={"kind":"move","unit":"fr_18","path":[p.e.unit_cell(p.e.state.units[0]),p.e.index(Vector2i(18,5))]}
 check(not Woods94.permits(p.e,p.d,0,departure,p.wood),"optional departure cannot pull a safe forest regiment into open ground")
 e=small(["fr_13","fr_14","qg_fr_Raoult","pru_36","pru_37"],[[4,0],[5,1],[7,0],[4,1],[3,0]])
 e.state.units[2].done=true;e.state.units[4].strength=400;e.state.units[4].casualties=2500;e.refresh_support(false);e.refresh_intel();p=plan94(e);before=p.e.state.duplicate(true)
 order=Routes94.clear_source(p.e,p.d,p.b)
 check(order.get("v94_corridor_fire",false) and order.target=="pru_36","volley targets the actual source blocker rather than a nearby unrelated weak unit")
 check(p.e.state==before,"corridor selection does not simulate damage on the real planning board")
 order=bot().choose(observed(e));check(order.get("v94_corridor_fire",false) and order.target=="pru_36" and dispatch(e,order) and e.validate(e.state),"production controller pays the source-opening volley without bypassing double-cut assault restrictions")
 e=small(["fr_9","qg_fr_Pellé","pru_36","pru_37","pru_38"],[[10,3],[8,0],[12,5],[12,7],[10,7]])
 p=plan94(e);var destination=p.e.index(Vector2i(11,6));var reach=p.e.reach(0);before=p.e.state.duplicate(true);occ=p.e.planning_occupants.duplicate()
 check(reach.costs.has(destination),"entering the test pocket remains legal in the unchanged movement engine")
 if reach.costs.has(destination):
  order=p.b.Global93.Sector.move_order(p.e,0,destination,reach)
  check(not Routes94.permits(p.e,p.d,0,order),"fresh post-move networks reject a newly enclosed destination")
 check(p.e.state==before and p.e.planning_occupants==occ,"network forecasts restore all hypothetical occupancy")
 e=small(["qg_fr_Pellé","fr_9","fr_10","pru_36"],[[8,0],[20,3],[20,4],[25,18]])
 e.state.units[1].done=false;e.state.units[2].done=false;e.refresh_support(false);e.refresh_intel();p=plan94(e);before=p.e.state.duplicate(true);occ=p.e.planning_occupants.duplicate();order=Routes94.reconnect_group(p.e,p.d)
 check(order.get("v94_group_hq",false) and p.e.state==before and p.e.planning_occupants==occ,"group reconnection forecasts the assigned HQ without changing member state")
 ap=int(e.state.units[0].ap);cost=e.path_cost(order.path,0) if order.has("path") else -1
 check(order.get("kind","")=="move" and dispatch(e,order) and e.state.units[0].ap==ap-cost and e.state.units[1].command_ok and e.state.units[2].command_ok,"actual paid HQ move reconnects its own two regiments")
 e=forest94([21,9],[19,5]);var store=Store.new("user://v94_woodland.json","v94");var loaded=Rules.new(e.pack)
 check(store.save_game(e) and store.load_game(loaded) and JSON.parse_string(JSON.stringify(e.state))==JSON.parse_string(JSON.stringify(loaded.state)),"full woodland state roundtrips without a new saved planning field")
 check(bot().choose(observed(e))==bot().choose(observed(loaded)),"same forest decision reconstructs after loading")
 e.state.ai_difficulty="medium";view=observed(e);var normal=load("res://war_engine/ai/v75_normal_ai.gd").new();normal.profiles=profiles
 check(bot().choose(view)==normal.choose(view) and is_equal_approx(e.french_fire_received_factor(),.85),"Normal keeps the exact V75 decisions and fifteen-percent protection")
 e.state.ai_difficulty="hard";check(is_equal_approx(e.french_fire_received_factor(),.75),"Hard retains twenty-five-percent protection")
 var horse=small(["fr_26","qg_fr_Raoult","pru_36"],[[15,4],[12,3],[25,18]]);var hp=plan94(horse);var start=horse.unit_cell(horse.state.units[0]);var adjacent=horse.index(Vector2i(14,4));var saved=hp.e.state.duplicate(true);var occupation=hp.e.planning_occupants.duplicate()
 var forward={"kind":"move","unit":"fr_26","path":[start,adjacent],"v911_safe_withdrawal":true};var outward=Routes94.permits(hp.e,hp.d,0,forward)
 var x=hp.e.cell(adjacent);hp.e.set_planning_cell(0,[x.x,x.y]);hp.d=hp.b.current_defence(hp.e)
 var reverse={"kind":"move","unit":"fr_26","path":[adjacent,start],"v911_safe_withdrawal":true};var inward=Routes94.permits(hp.e,hp.d,0,reverse)
 check(not(outward and inward),"same-board cavalry fallback cannot accept both halves of a paid oscillation")
 hp.e.set_planning_cell(0,[15,4]);hp.e.planning_occupants=occupation;hp.d=hp.b.current_defence(hp.e)
 check(hp.e.state==saved and hp.e.planning_occupants==occupation,"cavalry progress forecast restores unit state and occupancy")
 var rearward={"kind":"move","unit":"fr_26","path":[start,horse.index(Vector2i(15,3))],"v911_safe_withdrawal":true}
 check(Routes94.permits(hp.e,hp.d,0,rearward),"native linked rearward cavalry withdrawal remains possible")
 forward.erase("v911_safe_withdrawal")
 check(Routes94.permits(hp.e,hp.d,0,forward),"ordinary cavalry approach is not rejected by fallback-only progress criteria")
 check(hp.b.cavalry_fallback(hp.e,0).is_empty() and hp.e.state==saved,"a currently safe cavalry post holds rather than searching a redundant fallback")
 view=observed(e);view.state.units=view.state.units.filter(func(u):return int(u.side)==0);view.pack.units=view.state.units.duplicate(true);before=view.duplicate(true);order=bot().choose(view)
 check(order.kind not in ["fire","assault"] and view==before,"no unseen cannon or infantry is invented by the new planner")
 print("V94 WOODLAND FIRE AND CORRIDORS ",checks-failures,"/",checks);quit(1 if failures else 0)
