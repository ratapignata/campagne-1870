extends "res://tests/v43/test_v4317_ai.gd"
const Sector=preload("res://war_engine/ai/french_sector_plan.gd")
const Reference701=preload("res://tests/reference_v701/tactical_ai.gd")
const Planning=preload("res://war_engine/ai/planning_engine.gd")
const Defence=preload("res://war_engine/ai/french_defence.gd")
const Links=preload("res://war_engine/core/support.gd")
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var e=small(["fr_9","fr_7","fr_14","qg_fr_Pellé","pru_36"],[[13,8],[11,5],[18,6],[11,3],[13,12]])
 var goal=e.index(Vector2i(13,10));e.pack.map.tiles[goal]="village"
 var brain=bot();var view=observed(e);var untouched=view.duplicate(true);var original=e.state.duplicate(true);var action=brain.choose(view)
 check(action.kind=="move" and action.unit=="fr_9" and int(action.path[-1])==goal,"assigned infantry actually occupies Wœrth rather than only its surroundings")
 check(view==untouched and e.state==original,"occupation forecast changes neither observation nor live world")
 var cost=0
 for k in range(1,action.path.size()):cost+=e.step_cost(0,action.path[k-1],action.path[k])
 check(dispatch(e,action) and e.state.units[0].cell==[13,10] and e.state.units[0].ap==16-cost,"garrison arrives through native movement and pays exact terrain AP")
 check(e.state.units[1].cell==[11,5] and e.state.units[2].cell==[18,6],"other two objective garrisons are retained")
 action=brain.choose(observed(e))
 check(action.kind=="fire" and action.unit=="fr_9" and dispatch(e,action),"new village garrison uses its remaining real volley before optional fortification")
 check(not e.state.units[0].entrenched and e.state.units[0].ap==0 and e.state.objective_owners.elsasshausen==0,"firing and ownership remain native, with no free entrenchment")
 # V76: a three-hex threat allows a lateral screen which retains the gun lane.
 # The two-hex blocking-screen case is tested separately as a refusal.
 e=small(["art_fr_Pellé0","fr_8","fr_7","fr_9","fr_14","pru_36","qg_fr_Pellé"],[[12,6],[12,5],[11,5],[13,10],[18,6],[15,6],[9,2]])
 e.state.units[0].deployed=true;e.state.units[1].done=false
 view=observed(e);var screen_plan=Planning.new(view.pack,view.state);var screen_def=Defence.new();screen_def.prepare(screen_plan,Links.strict_networks(screen_plan,0));action=Sector.cover_battery(screen_plan,screen_def)
 check(action.kind=="move" and action.unit=="fr_8" and dispatch(e,action),"spare infantry actually takes its assigned battery-screen position")
 check(e.state.units[1].ap>=int(e.weapon(1).ap) and e.state.units[1].ap<16 and e.state.units[0].ap==16,"escort pays its move, retains a rifle volley and grants no gun AP")
 check(e.state.units[2].cell==[11,5] and e.state.units[3].cell==[13,10] and e.state.units[4].cell==[18,6],"battery escort never strips the three objective garrisons")
 # Reproduce the confirmed road approach: a screen is not an impassable wall.
 e=small(["art_fr_Raoult0","fr_7","fr_9","fr_14","pru_37","qg_fr_Raoult","pru_39"],[[14,9],[11,5],[13,10],[18,6],[13,11],[11,3],[14,12]])
 e.state.units[0].deployed=true;view=observed(e);untouched=view.duplicate(true)
 var escape_world=Rules.new(e.pack,e.state.duplicate(true));escape_world.normalize()
 var old=Reference701.new();old.profiles=profiles;var baseline=old.choose(view)
 brain=bot();action=brain.choose(view)
 check(baseline.kind=="fire" and baseline.unit=="art_fr_Raoult0","V70.1 reproduces the exposed gun shot before the road assault")
 check(not (action.kind=="fire" and action.unit=="art_fr_Raoult0") and view==untouched,"new planner recognizes the observed native road assault without mutating intel")
 var zone=Sector.assault_zone(Planning.new(view.pack,view.state),4)
 check(zone.has(e.unit_cell(e.state.units[0])),"native approach forecast reaches the screened battery")
 e.state.side=1
 check(e.move(4,[343,344,314])=="moved" and e.state.units[4].ap==12,"real enemy spends one PA on the two road steps")
 check(e.assault_status(4,0)=="ok","real unchanged engine permits the three-PA assault after that road approach")
 brain=bot();var saved=escape_world.state.duplicate(true);action=brain.choose(observed(escape_world))
 check(action.kind=="limber" and action.unit=="art_fr_Raoult0" and dispatch(escape_world,action),"threatened gun really limbers before spending its escape PA on a shot")
 check(escape_world.state.units[0].ap==12,"limber consumes the existing one PA")
 action=brain.choose(observed(escape_world))
 check(action.kind=="move" and action.unit=="art_fr_Raoult0" and dispatch(escape_world,action),"queued gun escape executes as a real legal move")
 check(not zone.has(escape_world.unit_cell(escape_world.state.units[0])) and escape_world.validate(escape_world.state),"battery reaches a cell outside the native road-assault zone")
 # Reloading ends activation: a critical objective defence retains a real
 # depleted-ammunition shot, rather than granting new ammo or an extra action.
 e=small(["art_fr_Pellé0","pru_36","qg_fr_Pellé"],[[10,2],[11,6],[9,1]])
 e.state.units[0].deployed=true;e.state.units[0].ammo_level=2
 var reload_copy=Rules.new(e.pack,e.state.duplicate(true));reload_copy.normalize()
 view=observed(e);untouched=view.duplicate(true);var former=Reference701.new();former.profiles=profiles
 var reload_order=former.choose(view);action=bot().choose(view)
 check(e.rest_status(0)=="ok" and is_equal_approx(e.ammo_factor(0),0.65),"critical gun fixture has legal recovery and real depleted ammunition")
 check(reload_order.kind=="rest" and action.kind=="fire" and action.unit=="art_fr_Pellé0" and view==untouched,"same observed objective crisis produces a shot instead of the old automatic reload")
 check(dispatch(reload_copy,reload_order) and reload_copy.state.units[0].done and not reload_copy.can_act(0) and reload_copy.state.shots==0,"reference recovery really ends the native activation without a shot")
 check(dispatch(e,action) and e.state.units[0].ap==4 and e.state.events[-1].loss>0,"new cannon shot is real, damages the target and pays three PA")
 check(e.state.shots==1 and is_equal_approx(e.ammo_factor(0),0.65) and e.state.units[0].ammo_level==2,"one additional real shot uses the existing ammo penalty without replenishment")
 # A ready village garrison uses both existing two-PA rifle opportunities.
 e=small(["fr_9","fr_7","fr_14","qg_fr_Pellé","pru_36"],[[13,10],[11,5],[18,6],[11,3],[13,13]])
 e.pack.map.tiles[goal]="village";e.state.units[0].entrenched=true
 brain=bot()
 for k in range(2):
  action=brain.choose(observed(e));check(action.kind=="fire" and action.unit=="fr_9" and dispatch(e,action),"prepared infantry executes each legal rifle volley")
 check(e.state.units[0].ap==0 and e.state.units[0].cell==[13,10] and e.state.units[0].entrenched,"two real shots consume four PA without abandoning the fortified village")
 action=brain.choose(observed(e));check(action.kind=="end","no third free rifle shot")
 # Fully observed real double-cut pocket, with an actual legal reconnection.
 e=small(["fr_9","fr_7","qg_fr_Pellé","pru_36","pru_37","pru_38"],[[13,7],[11,5],[11,3],[12,7],[14,7],[13,8]])
 check(not e.state.units[0].command_ok and not e.state.units[0].supply_ok,"pocket fixture has native double cut, not a fabricated loss of links")
 e.state.units[0].turn_ap_limit=8;e.state.units[0].ap=8;e.state.units[0].isolation_turns=1
 brain=bot();view=observed(e);untouched=view.duplicate(true);action=brain.choose(view)
 check(action.kind=="move" and action.unit=="fr_9" and dispatch(e,action),"cut infantry executes a real escape before optional preparation")
 check(e.state.units[0].command_ok or e.state.units[0].supply_ok,"the native post-movement update actually restores a liaison")
 check(e.state.units[0].isolation_turns==0 and e.state.units[0].prisoners==0 and view==untouched,"restored liaison clears isolation under unchanged rules; observation intact")
 check(e.state.units[0].ap<=4 and e.validate(e.state),"escape pays its real AP without offensive reset")
 # Occupation must never override an impassable path.
 e=small(["fr_9","fr_7","fr_14","qg_fr_Pellé","pru_36"],[[13,8],[11,5],[18,6],[11,3],[13,12]])
 e.pack.map.tiles[goal]="water";view=observed(e);var planning=Planning.new(view.pack,view.state);var defence=Defence.new();defence.prepare(planning,Links.strict_networks(planning,0))
 check(Sector.occupy_woerth(planning,defence).is_empty(),"garrison planner cannot cross an illegal terrain destination")
 # A unit occupying the village is respected: no stacking or displacement.
 e=small(["fr_9","fr_7","fr_14","qg_fr_Pellé","pru_36","art_fr_Pellé0"],[[13,8],[11,5],[18,6],[11,3],[13,12],[13,10]])
 view=observed(e);planning=Planning.new(view.pack,view.state);defence=Defence.new();defence.prepare(planning,Links.strict_networks(planning,0))
 check(Sector.occupy_woerth(planning,defence).is_empty(),"occupied Wœrth never receives an illegal second unit")
 # French Normal now reproduces V70.4 Hard; Prussian policies retain V70.1.
 for side in [0,1]:
  for mode in ["medium","hard"]:
   if side==0 and mode=="hard":continue
   e=small(["fr_9","fr_7","qg_fr_Pellé","pru_36","pru_37","qg_pr_Sandrart"],[[13,9],[11,5],[11,3],[13,11],[14,11],[13,14]])
   e.state.side=side;e.state.ai_difficulty=mode
   for u in e.state.units:u.done=false
   var current=bot();var previous=load("res://tests/reference_v75/tactical_ai.gd").new() if side==0 else Reference701.new();previous.profiles=profiles
   for step in range(8):
    var seen=[]
    for n in range(e.state.units.size()):
     if int(e.state.units[n].side)!=side:seen.append(n)
    view=e.observation(side,seen);var stamp=view.duplicate(true);var reference_view=view.duplicate(true)
    if side==0:reference_view.state.ai_difficulty="hard"
    var expected=previous.choose(reference_view);action=current.choose(view)
    check(action==expected and current.relocation==previous.relocation and view==stamp,"selected V75 French Normal / preserved Prussian policy and relocation state")
    check(dispatch(e,action) and e.validate(e.state),"preserved policy executes a real legal order")
    if action.kind=="end":break
 var world=Rules.new(data);world.new_game(1,"hard");var twin=Rules.new(data);twin.state=world.state.duplicate(true);twin.state.units[twin.unit_index("pru_55")].cell=[29,19];twin.refresh_intel();world.refresh_intel()
 check(world.observation(0)==twin.observation(0) and bot().choose(world.observation(0))==bot().choose(twin.observation(0)),"new garrison/rescue planning never reads hidden units")
 var store=Store.new("user://v702.json","v702");var resumed=Rules.new(data)
 check(store.save_game(world) and store.load_game(resumed) and world.state==resumed.state,"new policy retains the exact native save roundtrip")
 print("V70.2 GARRISON/FIRE/RESCUE ",checks-failures,"/",checks);quit(1 if failures else 0)
