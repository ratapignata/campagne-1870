extends "res://tests/v43/test_v88_defence.gd"
const Edge=preload("res://war_engine/ai/french_cavalry_eastern_edge.gd")

func world(near_gun: bool=false):
 var pack=data.duplicate(true);pack.units=[];pack.rules.fog.enabled=false
 var ids=["fr_29","fr_30","qg_fr_Lartigue","fr_7","fr_9","fr_14","art_pr_Schachtmeyer0"]
 var cells=[[21,7] if near_gun else [23,6],[21,6],[19,3],[11,5],[13,10],[18,6],[23,9] if near_gun else [26,13]]
 for id in ids:
  for u in data.units:
   if u.id==id:pack.units.append(u.duplicate(true))
 for n in range(pack.units.size()):pack.units[n].cell=cells[n];pack.units[n].arrival_turn=1
 var e=Rules.new(pack);e.new_game(1,"hard");e.state.turn=3;e.state.side=0;e.state.seed=18708803;e.state.ai_style=0
 for n in range(e.state.units.size()):
  e.state.units[n].formation="none" if e.cavalry(n) or e.artillery(n) else "line"
  e.state.units[n].done=not e.cavalry(n)
 e.refresh_support(false);e.refresh_intel();return e

func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var e=world();var p=prepare88(e);var plan=Edge.context(p.e,p.d);var initial=p.e.state.duplicate(true);var occupancy=p.e.planning_occupants.duplicate()
 check(e.validate(e.state),"real map reserve fixture is natively valid")
 check(not plan.is_empty() and plan.reserves.size()==2,"one shared pair of local reserves is selected")
 for c in [[21,6],[21,7],[21,8]]:check(e.index(Vector2i(c[0],c[1])) in plan.posts,"requested eastern forest edge is a legal staging band")
 check(e.index(Vector2i(21,4)) not in plan.posts,"northern detour is an approach, not the final waiting post")
 check(e.index(Vector2i(18,11)) not in plan.posts and e.index(Vector2i(14,8)) not in plan.posts,"southern and central diversions are outside the mission")
 var action=Edge.stage(p.e,p.d,plan)
 check(action.get("kind","")=="move" and action.unit=="fr_29" and int(action.path[-1]) in plan.posts,"arrival beside the eastern edge uses the requested sector")
 check(p.e.state==initial and p.e.planning_occupants==occupancy,"post assessment restores all planning state and occupancy")
 if action.get("kind","")!="move":quit(1);return
 var full_order=bot().choose(observed(e))
 check(full_order.get("kind","")=="move" and full_order.get("eastern_cavalry_post",false) and int(full_order.path[-1]) in plan.posts,"full Hard controller actually orders the reserve onto the eastern edge")
 var n=e.unit_index(action.unit);var ap=int(e.state.units[n].ap);var cost=e.path_cost(action.path,n)
 check(dispatch(e,action) and e.state.units[n].ap==ap-cost and e.validate(e.state),"reserve actually pays its legal route to the edge")
 check(e.state.units[n].command_ok and e.state.units[n].supply_ok and not e.state.units[n].encircled,"arrived reserve keeps the native liaisons")
 var brain=bot();var view=observed(e);var before=view.duplicate(true);action=brain.choose(view)
 check(view==before and action.kind=="end","waiting reserves are not reassigned to central raids when no charge is possible")
 var store=Store.new("user://eastern_edge.json","eastern-edge");var restored=Rules.new(e.pack)
 var saved_game=store.save_game(e);var loaded_game=store.load_game(restored)
 check(saved_game and loaded_game and JSON.parse_string(JSON.stringify(restored.state))==JSON.parse_string(JSON.stringify(e.state)),"waiting assignment survives the unchanged native save schema")
 check(bot().choose(observed(restored)).kind=="end","fresh controller reconstructs safe waiting after load")
 # An affordable road detour can complete the northern approach in one turn.
 # The second regiment must finish its southern approach over two real turns.
 var west=world();west.state.units[0].cell=[18,7];west.state.units[1].cell=[18,8];west.refresh_support(false);west.refresh_intel()
 p=prepare88(west);plan=Edge.context(p.e,p.d);action=Edge.stage(p.e,p.d,plan)
 check(action.get("kind","")=="move" and action.unit=="fr_29" and int(action.path[-1]) in plan.posts and west.path_cost(action.path,0)<=west.state.units[0].ap,"native road detour can reach the edge without a free jump")
 west.state.units[0].done=true;p=prepare88(west);plan=Edge.context(p.e,p.d);action=Edge.stage(p.e,p.d,plan)
 check(action.get("kind","")=="move" and action.get("eastern_cavalry_approach",false) and int(action.path[-1]) not in plan.posts,"western reserve receives a partial native route to the actual edge")
 if action.get("kind","")!="move":quit(1);return
 var western_unit=action.unit;var wn=west.unit_index(western_unit);ap=int(west.state.units[wn].ap);cost=west.path_cost(action.path,wn)
 check(dispatch(west,action) and west.state.units[wn].ap==ap-cost and west.validate(west.state),"partial forest approach pays its actual native AP")
 check(west.state.units[wn].command_ok and west.state.units[wn].supply_ok,"partial approach retains both native liaisons")
 west.end_side();west.end_side();west.state.units[0].done=true;p=prepare88(west);plan=Edge.context(p.e,p.d);action=Edge.stage(p.e,p.d,plan)
 check(action.get("kind","")=="move" and action.unit==western_unit and int(action.path[-1]) in plan.posts,"next real activation completes the same reserve's edge approach")
 check(dispatch(west,action) and west.unit_cell(west.state.units[wn]) in plan.posts and west.validate(west.state),"western reserve actually arrives on the requested open edge")
 # Native paid approach, then the existing 2-PA charge; no target is moved
 # into range between the two orders and no extra movement budget is given.
 e=world(true);brain=bot();view=observed(e);before=view.duplicate(true);action=brain.choose(view)
 check(view==before and action.kind=="move" and action.get("eastern_cavalry_interception",false),"identified marching Schachtmeyer battery gets a real interception approach")
 if action.kind!="move":quit(1);return
 n=e.unit_index(action.unit);ap=int(e.state.units[n].ap);cost=e.path_cost(action.path,n)
 check(dispatch(e,action) and e.state.units[n].ap==ap-cost and e.state.units[n].ap>=8,"approach pays movement and reserves the unchanged charge budget")
 action=brain.choose(observed(e));ap=int(e.state.units[n].ap)
 check(action.kind=="assault" and action.target=="art_pr_Schachtmeyer0","approach continues with the actual observed battery charge")
 check(dispatch(e,action) and e.state.units[n].ap==ap-8 and e.state.events[-1].kind=="charge" and e.validate(e.state),"native charge costs exactly two PA and applies native combat")
 # Deployment and corps identity are unknown in level-one enemy reports.
 e=world(true);view=observed(e)
 for u in view.state.units:
  if int(u.side)==1:u.name_key="fog_artillery";u.number=0;u.deployed=false
 var planning=Planning.new(view.pack,view.state);var h=H88.new();h.profiles=profiles;h.settings=profiles.hard;var d=h.current_defence(planning);plan=Edge.context(planning,d);initial=planning.state.duplicate(true);occupancy=planning.planning_occupants.duplicate()
 check(Edge.intercept(planning,d,h,plan).is_empty(),"unidentified gun is not assumed limbered or assigned to a hidden corps")
 check(planning.state==initial and planning.planning_occupants==occupancy,"filtered interception leaves the observation world untouched")
 view=e.observation(0,[])
 # Explicitly omit enemy units as a second independent hidden-target check.
 view.state.units=view.state.units.filter(func(u):return int(u.side)==0);view.pack.units=view.state.units.duplicate(true)
 planning=Planning.new(view.pack,view.state);h=H88.new();h.profiles=profiles;h.settings=profiles.hard;d=h.current_defence(planning)
 check(Edge.intercept(planning,d,h,Edge.context(planning,d)).is_empty(),"no interception reads an enemy absent from the observation")
 e=world(true);e.state.units[-1].cell=[22,7];e.refresh_support(false);e.refresh_intel();p=prepare88(e);plan=Edge.context(p.e,p.d)
 check(not Edge.holding(p.e,p.d,0,plan),"an adjacent observed enemy releases waiting cavalry instead of pinning it to a doomed post")
 e=world();e.state.objective_owners["niederwald"]=1;p=prepare88(e)
 check(Edge.context(p.e,p.d).is_empty(),"loss of Niederwald releases the optional edge mission")
 e=world();e.state.units[0].command_ok=false;e.state.units[0].supply_ok=false;p=prepare88(e);plan=Edge.context(p.e,p.d)
 check(0 not in plan.reserves,"double-cut cavalry is not pinned to an offensive waiting post")
 check(is_equal_approx(e.french_fire_received_factor(),.75),"Hard protection remains twenty-five percent")
 e.state.ai_difficulty="medium";check(is_equal_approx(e.french_fire_received_factor(),.85),"Normal protection remains fifteen percent")
 print("EASTERN CAVALRY EDGE ",checks-failures,"/",checks);quit(1 if failures else 0)

func bot():
 var a=AI.new();a.profiles=profiles;return a
