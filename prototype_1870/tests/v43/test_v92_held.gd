extends "res://tests/v43/test_v92_defence.gd"
class Tracked:
 extends "res://war_engine/ai/french_hard_v92.gd"
 var declines=0
 func declined_sortie(e,n):
  declines+=1;super.declined_sortie(e,n)
func tracker():
 var b=Tracked.new();b.profiles=profiles;return b
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var e=ambush(false);var b=tracker();var view=observed(e);var before=view.duplicate(true);var live=e.state.duplicate(true);var a=b.choose(view)
 check(a.kind=="end" and b.declines>0 and b.held_sorties.has("fr_29"),"unsafe charge without a paid extraction or screen is naturally held by the actual V92 controller")
 var declines=b.declines;a=b.choose(view)
 check(a.kind=="end" and b.declines==declines,"the same refused sortie is not recomputed on the next unchanged decision")
 check(view==before and e.state==live and int(e.state.units[0].ap)==16 and not e.state.units[0].done,"held status affects only a planning copy, never real AP/done, save state or observation")
 e.state.units[1].deployed=true;view=observed(e);a=b.choose(view)
 check(b.declines>declines,"a changed observed enemy deployment reopens and rechecks the held regiment")
 declines=b.declines;e.end_side();e.end_side();e.state.units[2].done=true;a=b.choose(observed(e))
 check(b.held_phase==str(e.state.turn)+":0" and (b.declines>declines or a.kind!="end"),"native next turn resets held choices without carrying a private loss of AP")
 e=small(["fr_9","qg_fr_Pellé","fr_7","pru_36"],[[10,3],[9,0],[10,5],[10,7]])
 b=tracker();view=observed(e);b.choose(view);var p=Planning.new(view.pack,view.state);var old_targets=b.held_targets(p,0);b.declined_sortie(p,0)
 e.state.units[2].done=false;var dest=e.index(Vector2i(11,5));var reach=e.reach(2);var route=b.Groups92.Sector.move_order(e,2,dest,reach)
 check(dispatch(e,route) and e.validate(e.state),"a friendly blocker really pays to clear the rifle lane")
 view=observed(e);p=Planning.new(view.pack,view.state);check(old_targets!=b.held_targets(p,0),"paid friendly movement creates a newly legal native four-hex volley")
 var fired=false;var immutable=true;var ap=int(e.state.units[0].ap)
 for step in range(4):
  view=observed(e);before=view.duplicate(true);a=b.choose(view);immutable=immutable and view==before
  if a.kind=="end":break
  var paid=dispatch(e,a)
  if a.kind=="fire" and a.unit=="fr_9":fired=paid;break
  if not paid:break
 check(fired and immutable and int(e.state.units[0].ap)==ap-8,"a held infantry regiment reopens and actually pays its newly available rifle shot after higher-priority paid preparation")
 e=relief_case92();b=tracker();a=b.choose(observed(e));check(a.get("v92_early_relief",false) and dispatch(e,a),"native first relief order really vacates Wœrth")
 view=observed(e);p=Planning.new(view.pack,view.state);b.declined_sortie(p,1);a=b.choose(view)
 check(a.kind=="move" and a.unit=="fr_10" and dispatch(e,a) and e.state.units[1].cell==[13,10],"a payable Wœrth replacement cannot be suppressed by previous holding memory")
 e=ambush(false);b=tracker();b.choose(observed(e));e.state=JSON.parse_string(JSON.stringify(e.state));e.normalize();var store=Store.new("user://v92_held.json","v92-held");var loaded=Rules.new(e.pack)
 check(store.save_game(e) and store.load_game(loaded) and e.state==loaded.state,"held strategic choices add no saved field and preserve complete save data")
 check(tracker().choose(observed(e))==tracker().choose(observed(loaded)),"fresh controllers reconstruct the same safe choice after native save/load")
 print("V92 HELD SORTIE REACTIVATION ",checks-failures,"/",checks);quit(1 if failures else 0)
