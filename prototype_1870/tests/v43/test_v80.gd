extends "res://tests/v43/test_v75.gd"
const Defence80=preload("res://war_engine/ai/french_defence_v80.gd")
const Logistics80=preload("res://war_engine/ai/french_logistics_v80.gd")
func planned(e) -> Array:
 var view=observed(e);var p=Planning.new(view.pack,view.state);var d=Defence80.new();d.prepare(p,Links.strict_networks(p,0));return [p,d]
func rear_fixture(enemy_cell: Array=[14,0]):
 var e=small(["fr_9","fr_7","fr_14","fr_10","qg_fr_Pellé","pru_46"],[[11,3],[11,5],[18,6],[13,10],[9,2],enemy_cell]);return e
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 # Historical V80 source-rescue fixture; V82 tests separately cover the new Reichshoffen position.
 data.rules.support.supply_sources[0]=[[11,1]]
 var e=rear_fixture([12,1]);e.state.units[0].cell=[12,2];var n=e.unit_index("pru_46");e.state.units[n].strength=350;e.state.units[n].casualties=e.state.units[n].initial_strength-350;e.refresh_support();e.refresh_intel()
 check(not e.state.units[0].supply_ok and e.state.units[0].command_ok and Links.strict_networks(e,0).supply.is_empty(),"observed raider blocks the actual source while native command remains intact")
 var pd=planned(e);var p=pd[0];var d=pd[1];var state=p.state.duplicate(true);var pack=p.pack.duplicate(true);var occupancy=p.planning_occupants.duplicate();var brain=load("res://war_engine/ai/french_hard_v80.gd").new();brain.profiles=profiles;brain.settings=profiles.hard;var action=Logistics80.counter(p,d,brain)
 check(not action.is_empty() and action.unit=="fr_9" and p.state==state and p.pack==pack and p.planning_occupants==occupancy,"source interception forecast restores all own state and occupancy")
 var view=observed(e);var before=view.duplicate(true);action=brain.choose(view);print("V80 SOURCE ",action)
 check(view==before and action.kind in ["move","assault"] and action.unit=="fr_9","actual Hard controller chooses a source-clearing interception from the same observation")
 var shots=e.state.assaults;var budget=int(e.state.units[0].ap)
 check(dispatch(e,action) and e.validate(e.state),"source interception starts with a real paid native order")
 if action.kind=="move":
  var path_cost=e.path_cost(action.path,0);check(e.state.units[0].ap==budget-path_cost,"approach reserves rather than invents the assault budget")
  action=brain.choose(observed(e));print("V80 SOURCE FOLLOW ",action)
  check(action.kind=="assault" and dispatch(e,action) and e.validate(e.state),"same-turn continuation legally assaults despite supply-only cut")
 check(e.state.assaults==shots+1,"one real assault is recorded; no free removal of the blocking raider")
 check(not Links.strict_networks(e,0).supply.is_empty() and e.state.units[0].supply_ok,"native combat outcome really reopens supply in the source-rescue fixture")
 check(e.state.units[1].cell==[11,5] and e.state.units[2].cell==[18,6] and e.state.units[3].cell==[13,10],"source rescue does not borrow any occupied objective garrison")
 # The original road from [12,3] to [12,2] costs half a PA and leaves the
 # real three-PA assault budget. The longer [11,3] approach does not.
 e=rear_fixture([12,1]);e.state.units[5].strength=350;e.state.units[5].casualties=e.state.units[5].initial_strength-350;e.refresh_support();pd=planned(e);brain=load("res://war_engine/ai/french_hard_v80.gd").new();brain.profiles=profiles;brain.settings=profiles.hard
 check(Logistics80.counter(pd[0],pd[1],brain).is_empty(),"off-road controlled approach cannot bypass the native extra movement cost")
 e.state.units[0].cell=[12,3];e.refresh_support();e.refresh_intel();brain=bot();action=brain.choose(observed(e));print("V80 ROAD COUNTER ",action)
 var approach=e.path_cost(action.path,0) if action.kind=="move" else -1
 check(action.kind=="move" and action.unit=="fr_9" and approach==2 and dispatch(e,action) and e.state.units[0].ap==14,"original road permits a paid half-PA approach, leaving the assault budget")
 var previous=e.state.duplicate(true);action=brain.choose(observed(e));var fresh=bot().choose(observed(e))
 check(action==fresh and action.kind=="assault" and e.state==previous,"next native assault is reconstructed even with a fresh controller")
 check(dispatch(e,action) and e.state.units[0].ap==2 and e.validate(e.state),"road approach and assault spend three and a half native PA")
 e=rear_fixture([12,1]);e.state.units[0].cell=[12,2];e.state.units[0].command_ok=false;e.state.units[0].supply_ok=false;pd=planned(e);brain=load("res://war_engine/ai/french_hard_v80.gd").new();brain.profiles=profiles;brain.settings=profiles.hard
 check(Logistics80.counter(pd[0],pd[1],brain).is_empty(),"double cut retains the native offensive prohibition even beside the source")
 e=rear_fixture([20,15]);pd=planned(e);p=pd[0];d=pd[1]
 check(d.supply_guards.has(0),"a real nearby spare watches the supply entry before a visible raid")
 brain=bot()
 for k in range(12):
  view=observed(e);before=view.duplicate(true);action=brain.choose(view)
  check(view==before and dispatch(e,action) and e.validate(e.state),"rear watch executes only legal native orders and keeps observations immutable")
  if action.kind=="end":break
 check(e.distance(e.unit_cell(e.state.units[0]),e.index(Vector2i(11,1)))<=3,"fallback objective planning cannot strip the established healthy source post")
 e=small(["fr_9","fr_7","fr_14","qg_fr_Pellé","pru_36"],[[12,5],[13,10],[18,6],[11,2],[15,10]])
 brain=bot();action=brain.choose(observed(e));print("V80 CENTRE ",action);var cost=e.path_cost(action.path,0) if action.kind=="move" else 0
 check(action.kind=="move" and action.unit=="fr_9" and dispatch(e,action) and e.state.units[0].cell==[11,5] and e.state.units[0].ap==16-cost,"healthy regiment actually occupies the three-star village and pays its route")
 check(e.state.units[1].cell==[13,10] and e.state.units[2].cell==[18,6],"centre occupation preserves the other two garrisons")
 action=brain.choose(observed(e));check(action.kind=="entrench" and action.unit=="fr_9" and dispatch(e,action),"centre garrison pays native entrenchment before contact")
 e=small(["art_fr_Pellé0","fr_9","fr_7","fr_14","qg_fr_Pellé","pru_36"],[[11,5],[12,5],[13,10],[18,6],[11,2],[25,15]])
 e.state.units[1].done=false;brain=bot();action=brain.choose(observed(e));print("V80 MAKE ROOM ",action)
 check(action.kind=="move" and action.unit=="art_fr_Pellé0" and dispatch(e,action) and e.validate(e.state),"initial gun vacates the village by a real move only after a legal replacement is checked")
 action=brain.choose(observed(e));check(action.kind=="move" and action.unit=="fr_9" and dispatch(e,action) and e.state.units[1].cell==[11,5],"infantry really fills the space left by the paid gun move")
 e=small(["art_fr_Pellé0","fr_9","qg_fr_Pellé","pru_36"],[[20,10],[19,9],[20,7],[20,15]])
 e.state.units[0].deployed=true;e.state.units[0].ammo_level=2;view=observed(e);before=view.duplicate(true);action=bot().choose(view);print("V80 GUN ",action)
 check(action.kind=="fire" and action.unit=="art_fr_Pellé0" and dispatch(e,action) and e.state.units[0].ap==4,"productive depleted cannon fires a real three-PA shot instead of optional recovery")
 check(view==before and e.state.units[0].ammo_level==2 and is_equal_approx(e.ammo_factor(0),0.65),"gun fire gives no ammunition, damage or AP bonus")
 e.state=JSON.parse_string(JSON.stringify(e.state));e.normalize();var store=Store.new("user://v80.json","v80");var loaded=Rules.new(e.pack)
 check(store.save_game(e) and store.load_game(loaded) and e.state==loaded.state,"new orders roundtrip through the unchanged save format")
 check(bot().choose(observed(e))==bot().choose(observed(loaded)),"source guard decisions are reconstructed deterministically after loading")
 var world=Rules.new(data);world.new_game(1,"hard");var twin=Rules.new(data,world.state.duplicate(true));twin.normalize();twin.state.units[twin.unit_index("pru_55")].cell=[29,19];world.refresh_intel();twin.refresh_intel()
 check(world.observation(0)==twin.observation(0) and bot().choose(world.observation(0))==bot().choose(twin.observation(0)),"supply defence cannot read a hidden enemy position")
 print("V80 SOURCE CENTRE FIRE ",checks-failures,"/",checks);quit(1 if failures else 0)
