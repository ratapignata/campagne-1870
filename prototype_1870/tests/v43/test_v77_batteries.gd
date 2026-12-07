extends "res://tests/v43/test_v76_batteries.gd"
const Old76=preload("res://tests/reference_v76/tactical_ai.gd")
func fixture():
 var e=small(["art_fr_Pellé0","fr_7","fr_9","fr_14","qg_fr_Pellé","pru_54"],[[10,5],[9,5],[13,10],[18,6],[9,2],[10,8]])
 # Actual impassable terrain, no fabricated AP or enemy movement allowance.
 for cell in e.neighbours(e.unit_cell(e.state.units[5])):e.pack.map.tiles[cell]="water"
 e.state.units[0].deployed=true
 return e
func old_bot():
 var b=Old76.new();b.profiles=profiles;return b
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var e=fixture();var view=observed(e);var before=view.duplicate(true);var former=old_bot().choose(view);var brain=bot();var action=brain.choose(view)
 check(former.kind=="limber" and action.kind=="fire" and action.unit=="art_fr_Pellé0","V76 false proximity alarm against blocked cavalry becomes a real V77 cannon shot")
 var foe=Rules.new(e.pack,e.state.duplicate(true));foe.state.side=1
 var reach=foe.reach(5);var approach=false
 for cell in reach.costs:
  if int(reach.costs[cell])+foe.assault_cost(5)<=int(foe.state.units[5].ap) and foe.distance(cell,foe.unit_cell(foe.state.units[0]))==1:approach=true
 check(not approach and e.fire_status(0,5)=="ok","native reach confirms no legal approach while the cannon lane is valid")
 check(view==before and dispatch(e,action) and e.validate(e.state),"firing does not mutate observation and uses unchanged native combat")
 check(e.state.units[0].ap==4 and e.state.shots==1 and e.state.events[-1].cannon,"one cannon shot really costs three of four PA")
 var start=e.state.units[0].cell.duplicate();action=brain.choose(observed(e))
 check(action.kind not in ["limber","move","fire"] and dispatch(e,action) and e.state.units[0].cell==start,"remaining one PA cannot produce a free shot or unproductive gun drift")
 # Weak adjacent mounted remnants cannot force an automatic evacuation.
 e=small(["art_fr_Pellé0","fr_7","fr_9","fr_14","qg_fr_Pellé","pru_54"],[[10,5],[9,5],[13,10],[18,6],[9,2],[11,6]])
 e.state.units[0].deployed=true;e.state.units[5].strength=40;e.state.units[5].casualties=int(e.state.units[5].initial_strength)-40
 view=observed(e);before=view.duplicate(true);action=bot().choose(view)
 check(e.attack_power_against(5,0)<e.defence_power_against(0,5),"adjacent remnant has genuinely inferior native melee power")
 check(action.kind=="fire" and action.unit=="art_fr_Pellé0" and view==before and dispatch(e,action),"gun can fire at an inferior adjacent threat instead of an automatic limber")
 # An infantry trapped across water can still shoot; never confuse it
 # with blocked, non-firing cavalry when evaluating a battery position.
 e=small(["art_fr_Pellé0","fr_7","fr_9","fr_14","qg_fr_Pellé","pru_37"],[[10,5],[9,5],[13,10],[18,6],[9,2],[10,7]])
 for cell in e.neighbours(e.unit_cell(e.state.units[5])):e.pack.map.tiles[cell]="water"
 e.state.units[0].deployed=true;view=observed(e);before=view.duplicate(true)
 var rifle_plan=Planning.new(view.pack,view.state);var rifle_def=Defence.new();rifle_def.prepare(rifle_plan,Links.strict_networks(rifle_plan,0))
 check(not Safety.assault_exposed(rifle_plan,rifle_def,0,rifle_plan.unit_cell(rifle_plan.state.units[0])) and Safety.smallarms_exposed(rifle_plan,rifle_def,0,rifle_plan.unit_cell(rifle_plan.state.units[0])),"blocked infantry assault does not remove a real two-hex Dreyse firing threat")
 action=bot().choose(view)
 # V80 can accept a bounded rifle threat across an impassable approach;
 # the same real volleys must force retreat once the crews are depleted.
 check(action.kind in ["fire","limber"] and view==before and dispatch(e,action) and e.validate(e.state),"gun either fires legally under bounded rifle exposure or pays its evacuation")
 var wounded=Rules.new(view.pack,view.state.duplicate(true));wounded.normalize();wounded.state.units[0].strength=80;wounded.state.units[0].casualties=170
 action=bot().choose(observed(wounded))
 check(action.kind=="limber" and dispatch(wounded,action) and wounded.state.units[0].ap==12 and wounded.validate(wounded.state),"same firing threat forces an actual paid escape for a depleted battery")
 # Full road approach remains urgent, including a wounded regiment.
 e=small(["art_fr_Pellé0","fr_7","fr_9","fr_14","qg_fr_Pellé","pru_37"],[[14,9],[11,5],[13,10],[18,6],[11,3],[13,11]])
 e.state.units[0].deployed=true;e.state.units[5].strength=800;e.state.units[5].casualties=2100
 view=observed(e);var p=Planning.new(view.pack,view.state);var d=Defence.new();d.prepare(p,Links.strict_networks(p,0));var state=p.state.duplicate(true);var cache=p.planning_occupants.duplicate(true)
 check(d.battery_exposed(p,0,p.unit_cell(p.state.units[0])),"real one-PA approach plus three-PA assault still threatens a gun")
 action=bot().choose(view);check(action.kind=="limber" and dispatch(e,action),"credible native road assault still triggers an actual paid evacuation")
 var margin=Safety.clearance(p,d,0,p.index(Vector2i(16,7)))
 check(margin>=0 and margin<=8 and p.state==state and p.planning_occupants==cache,"standoff forecast preserves AP, entrenchments, side and every occupancy entry")
 # Future attack AP never appear as an artificial enemy bonus.
 for u in p.state.units:
  if int(u.side)!=int(p.state.side):check(int(u.ap)==0 and u.done,"observed enemy AP remain sanitized after forecasts")
 # Complete save and reload of a corrected situation, no new save fields.
 e=fixture();e.state=JSON.parse_string(JSON.stringify(e.state));e.normalize()
 var store=Store.new("user://v77_battery.json","v77");var loaded=Rules.new(e.pack)
 check(store.save_game(e) and store.load_game(loaded) and e.state==loaded.state,"corrected battery position roundtrips through the unchanged save format")
 check(bot().choose(observed(e))==bot().choose(observed(loaded)),"same corrected order after save and reload")
 # Normal has no trace of the new Hard battery treatment.
 e=fixture();view=observed(e);view.state.ai_difficulty="medium";before=view.duplicate(true);var ref_view=view.duplicate(true);ref_view.state.ai_difficulty="hard"
 var normal=Previous75.new();normal.profiles=profiles
 check(bot().choose(view)==normal.choose(ref_view) and view==before,"French Normal retains V75 decisions even on the corrected Hard fixture")
 # Severe own losses justify actual cover without seeing the distant gun.
 e=fixture();e.state.units[0].strength=100;e.state.units[0].casualties=150
 var cover=e.index(Vector2i(9,4));e.pack.map.tiles[cover]="forest"
 view=observed(e);before=view.duplicate(true);brain=bot();action=brain.choose(view)
 check(action.kind=="limber" and action.unit=="art_fr_Pellé0" and int(action.path[-1])==cover,"major own losses choose reachable rear cover instead of another weak open-field shot")
 check(view==before and dispatch(e,action) and e.state.units[0].ap==12,"taking shelter pays the existing limber cost without changing observations")
 action=brain.choose(observed(e));check(action.kind=="move" and dispatch(e,action) and e.unit_cell(e.state.units[0])==cover,"damaged gun actually reaches covered terrain using native movement")
 check(e.state.units[0].strength==100 and e.state.units[0].casualties==150 and e.validate(e.state),"shelter grants no replacement crews, strength, AP or damage bonus")
 view=observed(e);p=Planning.new(view.pack,view.state)
 check(not Safety.needs_shelter(p,0,cover),"once covered, own attrition does not trigger an endless second shelter move")
 # Shelter farther away requires several paid turns, never a teleport.
 e=fixture();e.state.units[0].strength=100;e.state.units[0].casualties=150
 var distant=e.index(Vector2i(7,1));e.pack.map.tiles[distant]="forest"
 brain=bot();action=brain.choose(observed(e))
 check(action.kind=="limber" and int(action.path[-1])!=distant and dispatch(e,action),"distant shelter produces a real affordable first-stage plan")
 action=brain.choose(observed(e));var paid=e.path_cost(action.path,0)
 check(action.kind=="move" and paid<=12 and dispatch(e,action) and e.unit_cell(e.state.units[0])!=distant,"first stage spends the remaining native movement AP without reaching an unaffordable goal")
 check(e.state.units[0].strength==100 and e.validate(e.state),"staged shelter preserves strength and a valid complete state")
 print("V77 BATTERY FIRE ",checks-failures,"/",checks);quit(1 if failures else 0)
