extends "res://tests/v43/test_v75.gd"
const Positions=preload("res://war_engine/ai/french_rifle_positions.gd")
func position_fixture(escort: bool=true):
 var ids=["fr_9","fr_7","fr_8","fr_14","pru_36","qg_fr_Pellé"];var cells=[[10,5],[11,5],[13,10],[18,6],[10,9],[9,2]]
 if escort:ids.append("fr_12");cells.append([8,2])
 var e=small(ids,cells)
 # A worn observed opponent and an entrenched spare behind a wood. Terrain
 # changes belong only to this declared synthetic fixture, not the scenario.
 e.state.units[0].entrenched=true;e.state.units[4].strength=1200;e.state.units[4].casualties=e.state.units[4].initial_strength-1200
 for cell in [[10,5],[10,7],[9,5],[11,6]]:e.pack.map.tiles[e.index(Vector2i(cell[0],cell[1]))]="forest"
 return e
func planning(e) -> Array:
 var v=observed(e);var p=Planning.new(v.pack,v.state);var d=Defence.new();d.prepare(p,Links.strict_networks(p,0));return [p,d]
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var e=position_fixture();var pd=planning(e);var p=pd[0];var d=pd[1];var state=p.state.duplicate(true);var pack=p.pack.duplicate(true);var occupants=p.planning_occupants.duplicate();var zones=d.assault_zones.duplicate(true)
 check(e.fire_status(0,4)!="ok" and p.state.units[0].entrenched,"entrenched spare starts without a real firing lane")
 var action=Positions.choose(p,d)
 check(not action.is_empty() and action.kind=="move" and action.unit=="fr_9","silent spare can stage a covered firing position")
 check(p.state==state and p.pack==pack and p.planning_occupants==occupants and d.assault_zones==zones,"forecasts restore all positions, AP, entrenchment, occupancy, weapon variance and assault caches")
 var cost=e.path_cost(action.path,0);var before=observed(e);var original=before.duplicate(true);var chosen=bot().choose(before)
 check(chosen==action and before==original,"actual Hard controller selects the same paid staging order without modifying the observation")
 check(dispatch(e,action) and e.state.units[0].ap==16-cost and not e.state.units[0].entrenched and e.validate(e.state),"staging pays real movement and removes the old entrenchment")
 check(e.state.units[0].ap<8 and e.fire_status(0,4)=="no_ap","future firing forecast never grants a free shot now")
 check(e.state.units[1].cell==[11,5] and e.state.units[2].cell==[13,10] and e.state.units[3].cell==[18,6],"all three existing objective garrisons stay in place")
 e.state=JSON.parse_string(JSON.stringify(e.state));e.normalize();var store=Store.new("user://v79_positions.json","v79_positions");var loaded=Rules.new(e.pack)
 check(store.save_game(e) and store.load_game(loaded) and e.state==loaded.state,"staged state saves and reloads without a new persistent plan field")
 check(bot().choose(observed(e))==bot().choose(observed(loaded)),"same decision after saving between staging and firing")
 e.end_side();e.end_side();var brain=bot();var fired=false
 for k in range(35):
  action=brain.choose(observed(e))
  if action.kind=="end":break
  check(dispatch(e,action) and e.validate(e.state),"next activation uses only native legal actions")
  if action.kind=="fire" and action.unit=="fr_9":fired=true;break
 check(fired,"staged reserve actually fires on its next activation")
 e=position_fixture();e.state.units[0].done=true;pd=planning(e)
 check(Positions.choose(pd[0],pd[1]).is_empty(),"completed formation cannot acquire a firing move")
 e=position_fixture();e.state.units[0].command_ok=false;pd=planning(e)
 check(Positions.choose(pd[0],pd[1]).is_empty(),"new offensive positioning never ignores a command interruption")
 e=position_fixture();e.state.units[0].supply_ok=false;pd=planning(e)
 check(Positions.choose(pd[0],pd[1]).is_empty(),"new offensive positioning never ignores a supply interruption")
 e=position_fixture();pd=planning(e);p=pd[0];d=pd[1];d.guards[0]=p.unit_cell(p.state.units[0])
 check(Positions.choose(p,d).is_empty(),"a rear guard is not borrowed to open an optional rifle lane")
 d.guards.clear();d.battery_screens[0]=p.unit_cell(p.state.units[0])
 check(Positions.choose(p,d).is_empty(),"an artillery escort keeps its mission")
 d.battery_screens.clear();d.nieder_support[0]=p.unit_cell(p.state.units[0])
 check(Positions.choose(p,d).is_empty(),"Niederwald support keeps its mission")
 d.nieder_support.clear();d.garrisons[0]=p.unit_cell(p.state.units[0])
 check(Positions.choose(p,d).is_empty(),"assigned objective garrison keeps its mission")
 e=position_fixture(false);pd=planning(e);p=pd[0];d=pd[1]
 check(not Positions.keeps_support(p,d,0,p.index(Vector2i(10,7))),"the last natural HQ escort cannot leave its protection radius")
 e=position_fixture(true);pd=planning(e);p=pd[0];d=pd[1]
 check(Positions.keeps_support(p,d,0,p.index(Vector2i(10,7))),"a genuine replacement escort releases a spare formation")
 e=small(["fr_9","fr_7","fr_8","fr_14","pru_36","qg_fr_Pellé","fr_12","art_fr_Pellé0"],[[10,5],[11,5],[13,10],[18,6],[10,9],[9,2],[8,2],[10,4]])
 pd=planning(e);p=pd[0];d=pd[1]
 check(not Positions.keeps_support(p,d,0,p.index(Vector2i(10,7))),"the last natural battery screen is preserved even without a new screen assignment")
 print("V79 RIFLE POSITIONS ",checks-failures,"/",checks);quit(1 if failures else 0)
