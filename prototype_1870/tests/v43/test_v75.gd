extends "res://tests/v43/test_v701.gd"
const Prepared=preload("res://war_engine/ai/french_prepared_defence.gd")
const Planning=preload("res://war_engine/ai/planning_engine.gd")
const Defence=preload("res://war_engine/ai/french_defence.gd")
const Links=preload("res://war_engine/core/support.gd")
const Reference=preload("res://tests/reference_v704/tactical_ai.gd")
const NormalV75=preload("res://tests/reference_v75/tactical_ai.gd")
func former():
 var a=Reference.new();a.profiles=profiles;return a
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 # Same native road approach as the real-engine battery regression, this
 # time threatening a headquarters. No guess at a hidden enemy AP value.
 var e=small(["qg_fr_Raoult","fr_7","fr_9","fr_14","pru_37","fr_8"],[[14,9],[11,5],[13,10],[18,6],[13,11],[13,8]])
 var view=observed(e);var stamp=view.duplicate(true);var snapshot=e.state.duplicate(true);var brain=bot();var old=former().choose(view);var action=brain.choose(view)
 var p=Planning.new(view.pack,view.state);var d=Defence.new();d.prepare(p,Links.strict_networks(p,0));var planned=p.state.duplicate(true)
 check(Prepared.assault_danger(p,d,e.unit_cell(e.state.units[0])) and p.state==planned,"HQ approach forecast restores public planning state")
 var cache_before=p.planning_occupants.duplicate(true);Prepared.headquarters_escape(p,d)
 check(p.planning_occupants==cache_before and p.state==planned,"HQ path forecasts preserve every friendly transit occupant and all planning fields")
 var enemy=Rules.new(e.pack,e.state.duplicate(true));enemy.normalize();enemy.state.side=1
 check(enemy.move(4,[343,344,314])=="moved" and enemy.assault_status(4,0)=="ok","real enemy road movement legally leaves the full infantry assault budget")
 check(view==stamp and e.state==snapshot,"HQ and projected corridor forecasts change neither observation nor live state")
 check(action.kind=="move" and action.unit=="qg_fr_Raoult","threatened HQ escapes before optional pistol work")
 var cost=0
 for k in range(1,action.path.size()):cost+=e.step_cost(0,action.path[k-1],action.path[k])
 check(dispatch(e,action) and e.state.units[0].ap==16-cost and e.validate(e.state),"HQ uses a legal paid path without altering manpower")
 var final=e.unit_cell(e.state.units[0]);var supported=false
 for ally in [1,2,3,5]:
  if e.distance(final,e.unit_cell(e.state.units[ally]))<=3:supported=true
 check(not Prepared.assault_danger(p,d,final) and supported,"HQ reaches shelter outside observed assault zones near real infantry")
 check(e.state.units[3].command_ok and e.cell(final).y<=e.cell(e.index(Vector2i(14,9))).y,"HQ shelter keeps its assigned troops commanded and does not retreat toward the enemy front")
 # The flank penetration is detected while supply still works. A short
 # reconnection preserves a volley instead of using all PA on deep retreat.
 e=small(["fr_15","fr_17","fr_7","qg_fr_Raoult","pru_37","pru_38"],[[18,6],[19,5],[15,3],[15,2],[18,3],[20,5]])
 e.state.units[1].done=false;e.pack.map.tiles[e.unit_cell(e.state.units[1])]="forest"
 view=observed(e);stamp=view.duplicate(true);p=Planning.new(view.pack,view.state);d=Defence.new();d.prepare(p,Links.strict_networks(p,0));planned=p.state.duplicate(true)
 check(e.state.units[1].supply_ok and d.corridor_alerts.has(1),"visible rear pressure triggers anticipation before double isolation")
 old=former().choose(view);brain=bot();action=brain.choose(view)
 # V79 may cover this already chosen short escape with a paid volley.
 # Require the actual escape afterwards, retaining every original assertion.
 if action.kind=="fire":
  check(action.unit=="fr_17" and view==stamp and p.state==planned,"only the withdrawing wood formation may use a covering volley")
  check(dispatch(e,action) and e.validate(e.state),"covering volley is a real paid native shot")
  var remaining=int(e.state.units[1].ap);action=brain.choose(observed(e))
  check(action.kind=="move" and action.unit=="fr_17" and e.path_cost(action.path,1)<=remaining,"short corridor retreat remains executable after the volley")
  view=observed(e);stamp=view.duplicate(true)
 check(action.kind=="move" and action.unit=="fr_17" and view==stamp and p.state==planned,"threatened wood formation gets a real escape without mutating inputs")
 var paid_rifle=e.state.shots>0
 check(dispatch(e,action) and (paid_rifle or e.state.units[1].ap>=int(e.weapon(1).ap)) and e.state.units[1].ap<16,"short corridor evacuation preserves or has already spent the paid rifle budget")
 check(e.state.units[0].cell==[18,6] and e.state.objective_owners.niederwald==0,"single threatened flank does not automatically abandon the Niederwald garrison")
 var after=Links.strict_report(e,1,Links.strict_networks(e,0));check(after.supply_ok and not after.encircled and e.validate(e.state),"escaped formation remains supplied and legally connected")
 e=small(["fr_15","fr_17","fr_7","qg_fr_Raoult","pru_37"],[[18,6],[19,5],[15,3],[15,2],[18,9]])
 view=observed(e);p=Planning.new(view.pack,view.state);d=Defence.new();d.prepare(p,Links.strict_networks(p,0))
 check(d.corridor_alerts.is_empty(),"a lone frontal opponent does not trigger sector evacuation")
 # Dig before contact on a useful covered second line; use both native
 # opportunities once the protected infantry position is already prepared.
 # Existing centre and rear guards leave this forest unit as a true spare.
 e=small(["fr_9","pru_36","qg_fr_Pellé","fr_7","fr_8","fr_10","fr_14"],[[10,6],[10,12],[10,2],[11,5],[12,3],[13,10],[18,6]])
 e.pack.map.tiles[e.unit_cell(e.state.units[0])]="forest";brain=bot();action=brain.choose(observed(e))
 check(action.kind=="entrench" and dispatch(e,action) and e.state.units[0].ap==8,"forest second line prepares before rifle contact and pays two PA")
 e=small(["fr_9","pru_36","qg_fr_Pellé"],[[10,3],[10,6],[9,1]])
 e.state.units[0].entrenched=true;brain=bot()
 for k in range(2):
  action=brain.choose(observed(e));check(action.kind=="fire" and action.unit=="fr_9" and dispatch(e,action),"prepared rifle formation uses each real two-PA volley")
 check(e.state.units[0].ap==0 and e.state.units[0].cell==[10,3] and e.state.units[0].entrenched,"two volleys consume four PA while preserving the prepared position")
 # The gun retains one native depleted-ammo shot supporting the line, instead
 # of spending the activation reloading outside the old one-hex crisis radius.
 e=small(["art_fr_Pellé0","fr_7","pru_36","qg_fr_Pellé"],[[20,1],[19,3],[20,5],[19,0]])
 e.state.units[0].deployed=true;e.state.units[0].ammo_level=2;view=observed(e);stamp=view.duplicate(true)
 old=former().choose(view);brain=bot();action=brain.choose(view)
 check(old.kind=="rest" and action.kind=="fire" and action.unit=="art_fr_Pellé0","same supported battery position produces a shot instead of automatic recovery")
 check(view==stamp and dispatch(e,action) and e.state.units[0].ap==4 and e.state.events[-1].loss>0,"additional artillery contribution is a real three-PA shot")
 check(e.state.units[0].ammo_level==2 and is_equal_approx(e.ammo_factor(0),0.65),"existing depleted ammunition penalty remains in effect")
 # Canonicalize synthetic integer arrival metadata to the JSON-native form
 # used by real scenarios; then require exact full-state roundtrip.
 e.state=JSON.parse_string(JSON.stringify(e.state));e.normalize()
 var store=Store.new("user://v75.json","v75");var restored=Rules.new(e.pack)
 check(store.save_game(e) and store.load_game(restored) and restored.state==e.state,"complete modified-policy state roundtrips without a new save format")
 check(bot().choose(observed(e))==bot().choose(observed(restored)),"AI decision is deterministic after save/load")
 # New planners never see a hidden opponent, strength, AP or random seed.
 var world=Rules.new(data);world.new_game(1,"hard");var twin=Rules.new(data,world.state.duplicate(true));twin.normalize()
 twin.state.units[twin.unit_index("pru_55")].cell=[29,19];world.refresh_intel();twin.refresh_intel()
 check(world.observation(0)==twin.observation(0) and bot().choose(world.observation(0))==bot().choose(twin.observation(0)),"French V75 decisions cannot depend on hidden enemy locations")
 # Normal now uses the independent V75 reference; Prussian policies remain unchanged.
 for side in [0,1]:
  for mode in ["medium","hard"]:
   if side==0 and mode=="hard":continue
   for style in [0,1]:
    e=small(["art_fr_Pellé0","fr_7","pru_36","pru_37","qg_fr_Pellé","qg_pr_Sandrart"],[[10,5],[11,5],[10,8],[12,8],[9,2],[11,12]])
    e.state.side=side;e.state.ai_difficulty=mode;e.state.ai_style=style;e.state.units[0].deployed=true
    for u in e.state.units:u.done=false
    brain=bot();var reference=NormalV75.new();reference.profiles=profiles
    for step in range(6):
     var known=[]
     for n in range(e.state.units.size()):
      if int(e.state.units[n].side)!=side:known.append(n)
     view=e.observation(side,known);stamp=view.duplicate(true);var ref_view=view.duplicate(true)
     if side==0:ref_view.state.ai_difficulty="hard"
     action=brain.choose(view);var expected=reference.choose(ref_view)
     check(action==expected and brain.relocation==reference.relocation and view==stamp,"Normal France retains V75 and both Prussian modes remain unchanged")
     check(dispatch(e,action) and e.validate(e.state),"preserved policy executes unchanged native rules")
     if action.kind=="end":break
 print("V75 PREPARED FRENCH DEFENCE ",checks-failures,"/",checks);quit(1 if failures else 0)
