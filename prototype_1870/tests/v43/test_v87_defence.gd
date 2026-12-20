extends "res://tests/v43/test_v86_defence.gd"
const H87=preload("res://war_engine/ai/french_hard_v87.gd")
const D87=preload("res://war_engine/ai/french_defence_v87.gd")
const Fields87=preload("res://war_engine/ai/french_positions_v87.gd")

func hard86():
 var h=Hard86.new();h.profiles=profiles;return h
func prepare87(e):
 var view=observed(e);var p=Planning.new(view.pack,view.state);var h=H87.new();h.profiles=profiles;h.settings=profiles.hard
 return {"e":p,"d":h.current_defence(p)}
func battery87():
 var e=small(["art_fr_Pellé0","fr_7","fr_9","fr_14","qg_fr_Pellé","pru_36"],[[10,5],[9,5],[13,10],[18,6],[9,2],[10,10]])
 e.state.units[0].deployed=true;e.state.units[0].strength=150;e.state.units[0].casualties=100
 e.pack.map.tiles[e.index(Vector2i(9,4))]="forest"
 return e
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 # Prepare a useful covered post before opponents enter the old six-hex gate.
 var e=small(["fr_9","fr_7","fr_10","fr_14","qg_fr_Pellé","pru_36"],[[9,5],[11,5],[13,10],[18,6],[9,2],[25,18]])
 e.pack.map.tiles[e.unit_cell(e.state.units[0])]="forest"
 var p=prepare87(e);var stamp=p.e.state.duplicate(true);var pack=p.e.pack.duplicate(true);var occ=p.e.planning_occupants.duplicate()
 var a=Fields87.prepare(p.e,p.d)
 check(a.get("kind","")=="entrench" and a.unit=="fr_9","covered support position prepares before distant contact")
 check(p.e.state==stamp and p.e.pack==pack and p.e.planning_occupants==occ,"preparation selection preserves every planning state and occupancy")
 var brain=bot();var view=observed(e);var original=view.duplicate(true);a=brain.choose(view)
 check(a.kind=="entrench" and a.unit=="fr_9" and view==original and dispatch(e,a),"actual French Hard prepares the forest before optional travel")
 check(e.state.units[0].ap==8 and e.state.units[0].entrenched and e.validate(e.state),"preparation pays two PA with no new combat or save field")
 p=prepare87(e);check(Fields87.keep_position(p.e,p.d,0),"healthy linked prepared support post is retained")
 a=brain.choose(observed(e));check(not (a.kind=="move" and a.get("unit","")=="fr_9"),"optional assignment cannot immediately erase the paid forest earthwork")
 # A badly depleted formation remains eligible for actual relief/escape.
 e.state.units[0].strength=500;e.state.units[0].casualties=e.state.units[0].initial_strength-500;p=prepare87(e)
 check(not Fields87.keep_position(p.e,p.d,0),"prepared post does not trap a badly depleted regiment needing relief")
 # Productive guns with moderate historical attrition stay; real dangers and
 # badly depleted crews still use the existing paid escape.
 e=battery87();view=observed(e);original=view.duplicate(true);p=prepare87(e);stamp=p.e.state.duplicate(true);occ=p.e.planning_occupants.duplicate()
 var d85=D85.new();d85.prepare(p.e,Links.strict_networks(p.e,0))
 check(d85.battery_needs_shelter(p.e,0,p.e.unit_cell(p.e.state.units[0])) and not p.d.battery_needs_shelter(p.e,0,p.e.unit_cell(p.e.state.units[0])),"historical major losses alone no longer expel a viable productive battery")
 check(p.e.state==stamp and p.e.planning_occupants==occ,"productive-gun forecast restores AP, deployment, done, occupancy and state")
 a=hard86().choose(view);check(a.kind=="limber","V86 reference actually spends this cannon activation on shelter")
 brain=bot();a=brain.choose(view)
 check(a.kind=="fire" and a.unit=="art_fr_Pellé0" and view==original and dispatch(e,a),"V87 replaces that shelter with a native paid cannon shot")
 check(e.state.units[0].ap==4 and e.state.units[0].strength==150 and e.state.events[-1].cannon,"additional cannon shot costs three PA and grants no crews")
 a=brain.choose(observed(e));check(not (a.kind in ["move","limber"] and a.get("unit","")=="art_fr_Pellé0"),"remaining one PA cannot start useless drift from a useful safe battery position")
 e.end_side();e.end_side()
 for n in range(1,e.state.units.size()):
  if int(e.state.units[n].side)==0:e.state.units[n].done=true
 a=bot().choose(observed(e));check(a.kind=="fire" and a.unit=="art_fr_Pellé0" and dispatch(e,a),"same retained position produces a real cannon salvo next activation")
 e=battery87();e.state.units[0].strength=100;e.state.units[0].casualties=150;p=prepare87(e)
 check(p.d.battery_needs_shelter(p.e,0,p.e.unit_cell(p.e.state.units[0])),"old low-crew shelter safeguard remains")
 a=bot().choose(observed(e));check(a.kind=="limber" and dispatch(e,a),"badly depleted battery still pays its evacuation")
 e=battery87();e.state.units[0].command_ok=false;e.state.units[0].supply_ok=false;p=prepare87(e)
 check(not Fields87.keep_position(p.e,p.d,0),"productive position never freezes a genuinely double-cut gun")
 # Native road assault remains urgent, not merely a historical-loss alert.
 e=small(["art_fr_Pellé0","fr_7","fr_9","fr_14","qg_fr_Pellé","pru_37"],[[14,9],[11,5],[13,10],[18,6],[11,3],[13,11]])
 e.state.units[0].deployed=true;e.state.units[5].strength=800;e.state.units[5].casualties=2100
 a=bot().choose(observed(e));check(a.kind=="limber" and dispatch(e,a),"actual paid move-and-assault threat still evacuates the gun")
 # Full-state compatibility and exact decision reconstruction.
 e=battery87();e.state=JSON.parse_string(JSON.stringify(e.state));e.normalize();var store=Store.new("user://v87.json","v87");var loaded=Rules.new(e.pack)
 check(store.save_game(e) and store.load_game(loaded) and e.state==loaded.state,"V87 exact full-state roundtrip uses the unchanged save format")
 check(bot().choose(observed(e))==bot().choose(observed(loaded)),"same productive-gun decision after save/load")
 # V86's safe two-PA charge and paid approach are inherited intact.
 e=charge_case();a=bot().choose(observed(e));check(a.kind=="assault" and a.target=="art_pr_Sandrart0" and dispatch(e,a) and e.state.units[0].ap==8,"French cavalry still really charges observed Prussian artillery at two PA")
 e=charge_case(true);brain=bot();a=brain.choose(observed(e));check(a.kind=="move" and dispatch(e,a),"gun-charge approach remains a paid legal move")
 a=brain.choose(observed(e));check(a.kind=="assault" and dispatch(e,a),"gun-charge continuation is never suppressed as optional infantry travel")
 e=battery87();view=e.observation(0,[]);original=view.duplicate(true);a=bot().choose(view)
 check(a.kind!="fire" and view==original,"hidden enemies do not invent a productive battery target")
 check(is_equal_approx(e.french_fire_received_factor(),0.75),"Hard protection remains exactly twenty-five percent")
 e.state.ai_difficulty="medium";check(is_equal_approx(e.french_fire_received_factor(),0.85),"Normal protection remains exactly fifteen percent")
 print("V87 PREPARED POSITIONS AND CANNON STABILITY ",checks-failures,"/",checks);quit(1 if failures else 0)

func bot():
 var a=AI.new();a.profiles=profiles;return a
