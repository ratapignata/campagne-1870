extends "res://tests/v43/test_v91_defence.gd"
const Hard93=preload("res://war_engine/ai/french_hard_v93.gd")
const Global93=preload("res://war_engine/ai/french_encirclement_v93.gd")
func prepare93(e):
 var view=observed(e);var p=Planning.new(view.pack,view.state);var b=Hard93.new();b.profiles=profiles;return {"e":p,"b":b,"d":b.current_defence(p)}
func mors93():
 var e=small(["fr_19","fr_16","qg_fr_Lartigue","pru_36","pru_37"],[[28,10],[22,6],[21,7],[26,8],[26,10]])
 for u in e.state.units:
  if int(u.side)==0:u.done=false
 e.refresh_support(false);e.refresh_intel();return e
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 # Representative Morsbronn pincer, not a reconstruction of the player's save.
 var e=mors93();var t=prepare93(e);var p=t.e;var b=t.b;var d=t.d;var saved=p.state.duplicate(true);var occ=p.planning_occupants.duplicate();var pack=p.pack.duplicate(true)
 var r=Global93.report(p,d,0,p.unit_cell(p.state.units[0]))
 check(e.validate(e.state) and e.state.units[0].supply_ok and not e.state.units[0].encircled,"representative outpost still supplied before enclosure")
 check(r.danger and r.nearest>4 and r.foes==2,"unsupported pincer warning works ten hexes from Niederwald without a nearby group")
 var escape=Global93.retreat(p,d,0)
 check(escape.get("kind","")=="move" and escape.unit=="fr_19","outpost gets an affordable retreat without waiting for both links to fail")
 check(p.state==saved and p.pack==pack and p.planning_occupants==occ,"all forecasts restore native state, pack and occupancy")
 var view=observed(e);var before=view.duplicate(true);var brain=bot();var a=brain.choose(view)
 check(brain.french_hard_brain is Hard93 and a.get("v93_anticipatory_retreat",false) and a.unit=="fr_19" and view==before,"production dispatcher executes global early retreat on immutable observation")
 var ap=int(e.state.units[0].ap);var cost=e.path_cost(a.path,0);var start=e.unit_cell(e.state.units[0]);var friend=e.unit_cell(e.state.units[1])
 check(dispatch(e,a) and e.state.units[0].ap==ap-cost and e.validate(e.state),"actual escape pays native terrain costs without teleportation")
 check(not e.state.units[0].encircled and e.state.units[0].supply_ok and e.distance(e.unit_cell(e.state.units[0]),friend)<e.distance(start,friend),"real escape keeps an open supply route and approaches the line")
 # Equivalent outposts in western and southern map sectors use the same
 # actual dispatcher. No geographical recruitment radius is special-cased.
 for cells in [[[6,10],[3,6],[2,5],[8,8],[8,10]],[[10,16],[8,12],[6,10],[12,14],[12,16]]]:
  e=small(["fr_19","fr_16","qg_fr_Lartigue","pru_36","pru_37"],cells)
  for u in e.state.units:
   if int(u.side)==0:u.done=false
  e.refresh_support(false);e.refresh_intel();t=prepare93(e);p=t.e;d=t.d
  check(Global93.report(p,d,0,p.unit_cell(p.state.units[0])).danger,"same early warning in map sector "+str(cells[0]))
  view=observed(e);before=view.duplicate(true);a=bot().choose(view)
  check(a.get("v93_anticipatory_retreat",false) and a.unit=="fr_19" and view==before,"production global retreat outside the eastern woodland sector")
  ap=int(e.state.units[0].ap);cost=e.path_cost(a.path,0) if a.has("path") else -1
  check(a.kind=="move" and dispatch(e,a) and e.state.units[0].ap==ap-cost and not e.state.units[0].encircled and e.validate(e.state),"native paid escape remains open in each sector")
 # A supported forest front must keep its fieldworks and native fire.
 e=small(["fr_9","fr_8","qg_fr_Pellé","pru_36","pru_37"],[[20,7],[19,6],[17,3],[22,4],[24,7]])
 e.state.units[1].done=false
 for c in [[20,7],[19,6]]:e.pack.map.tiles[e.index(Vector2i(c[0],c[1]))]="forest"
 e.state.units[0].entrenched=true;t=prepare93(e);r=Global93.report(t.e,t.d,0,t.e.unit_cell(t.e.state.units[0]))
 check(not r.danger and r.friends==1,"neighboring native infantry counts as support rather than a blocked retreat")
 a=bot().choose(observed(e));check(a.kind=="fire" and a.unit=="fr_9" and dispatch(e,a) and e.state.units[0].entrenched and e.state.units[0].ap==8,"supported woodland line fires from fieldworks at its native cost")
 # An unsupported woodland departure cannot chase a gun into a visible pincer.
 e=small(["fr_9","qg_fr_Pellé","pru_36","pru_37","art_pr_Schachtmeyer0"],[[20,7],[19,3],[25,5],[27,9],[23,9]])
 e.pack.map.tiles[e.unit_cell(e.state.units[0])]="forest";e.state.units[0].entrenched=true;t=prepare93(e);p=t.e;d=t.d
 var at=p.index(Vector2i(23,8));var reach=p.reach(0);check(reach.costs.has(at),"exposed departure remains a native legal move")
 a=Global93.Sector.move_order(p,0,at,reach);saved=p.state.duplicate(true);occ=p.planning_occupants.duplicate()
 check(not Global93.permits(p,d,0,a) and p.state==saved and p.planning_occupants==occ,"global guard rejects the dangerous sortie without changing movement or live state")
 # One frontal opponent is not an encirclement; both paid shots remain.
 e=small(["fr_9","qg_fr_Pellé","pru_36"],[[10,3],[9,0],[10,7]]);e.state.units[0].entrenched=true;t=prepare93(e)
 check(not Global93.report(t.e,t.d,0,t.e.unit_cell(t.e.state.units[0])).danger,"single frontal opponent does not trigger a panic retreat")
 brain=bot()
 for k in range(2):
  a=brain.choose(observed(e));check(a.kind=="fire" and a.unit=="fr_9" and dispatch(e,a),"preserved V85 actual four-hex volley "+str(k))
 # Wœrth occupation/digging and productive artillery remain actual paid actions.
 e=small(["fr_9","fr_7","fr_14","qg_fr_Pellé","pru_36"],[[13,10],[11,5],[18,6],[11,8],[25,18]])
 a=bot().choose(observed(e));check(a.kind=="entrench" and dispatch(e,a) and e.state.units[0].entrenched and e.state.units[0].cell==[13,10],"Wœrth keeps and entrenches its garrison")
 e=battery87();a=bot().choose(observed(e));check(a.kind=="fire" and a.unit=="art_fr_Pellé0" and dispatch(e,a) and e.state.units[0].ap==4,"productive safe gun retains its V88 acquired three-PA shot")
 e=world(true);brain=bot();a=brain.choose(observed(e));check(a.kind=="move" and a.get("eastern_cavalry_interception",false) and dispatch(e,a),"safe V88 marching-gun interception still pays its approach")
 a=brain.choose(observed(e));check(a.kind=="assault" and dispatch(e,a) and e.state.events[-1].kind=="charge" and e.state.units[e.state.events[-1].shooter].ap>=0,"interception continues as a native two-PA charge")
 # Full save compatibility, including a real V92 fingerprint and original bytes.
 e=mors93();var path="user://v92_for_v93.json";var payload=JSON.stringify({"state":e.state,"previous":{}});var old_hash="6c26381aaa947eb75651c7560892acae92d32cd6e96231e83f551d8c87571f8a"
 var file=FileAccess.open(path,FileAccess.WRITE);file.store_string(JSON.stringify({"schema":1,"pack_hash":old_hash,"payload":payload,"checksum":payload.sha256_text()}));file.close()
 var original=FileAccess.get_file_as_bytes(path);var store=Store.new(path,FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json").sha256_text(),data.save_migrations);var loaded=Rules.new(e.pack)
 check(store.load_game(loaded) and JSON.parse_string(JSON.stringify(e.state))==JSON.parse_string(JSON.stringify(loaded.state)),"full V92 state loads under V93 through explicit fingerprint migration")
 check(FileAccess.get_file_as_bytes(path)==original,"loading old save leaves original bytes untouched")
 check(bot().choose(observed(loaded))==bot().choose(observed(e)),"same anticipatory decision reconstructed after native load")
 e.state.ai_difficulty="medium";view=observed(e);var normal=load("res://war_engine/ai/v75_normal_ai.gd").new();normal.profiles=profiles
 check(bot().choose(view)==normal.choose(view) and is_equal_approx(e.french_fire_received_factor(),.85),"Normal policy and fifteen-percent fire protection unchanged")
 e.state.ai_difficulty="hard";check(is_equal_approx(e.french_fire_received_factor(),.75),"Hard keeps twenty-five-percent fire protection")
 # Enemy-free observation never invents a pincer or target.
 view=observed(e);view.state.units=view.state.units.filter(func(u):return int(u.side)==0);view.pack.units=view.state.units.duplicate(true);before=view.duplicate(true);a=bot().choose(view)
 check(a.kind not in ["fire","assault"] and view==before,"no hidden enemy enters a global safety or targeting decision")
 print("V93 GLOBAL DEFENCE ",checks-failures,"/",checks);quit(1 if failures else 0)
