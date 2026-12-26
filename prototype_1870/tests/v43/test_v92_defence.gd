extends "res://tests/v43/test_v91_1_sorties.gd"
const H92=preload("res://war_engine/ai/french_hard_v92.gd")
const Safe92=preload("res://war_engine/ai/french_sortie_safety_v92.gd")
# Keep this archived V92-specific contract executable independently of the
# production router; V93's router and outcomes have their own active tests.
func fixed():
 var router=AI.new();router.profiles=profiles;router.french_hard_brain=H92.new();router.french_hard_brain.profiles=profiles;return router
func active(e):
 for u in e.state.units:u.done=false
 e.refresh_support(false);e.refresh_intel();return e
func planning(e):
 var view=observed(e);var p=Planning.new(view.pack,view.state);var b=H92.new();b.profiles=profiles;b.settings=profiles.hard
 return {"e":p,"b":b,"d":b.current_defence(p)}
func cavalry():
 var e=small(["fr_30","art_pr_Gersdorff0","art_pr_Schachtmeyer0","qg_fr_Lartigue"],[[24,8],[25,7],[23,6],[19,3]])
 for n in [1,2]:e.state.units[n].deployed=true
 return active(e)
func group_case():
 var e=small(["fr_15","fr_14","qg_fr_Raoult","pru_37","pru_38"],[[18,6],[15,5],[15,3],[19,5],[18,4]])
 for c in [[18,6],[17,5],[16,5]]:e.pack.map.tiles[e.index(Vector2i(c[0],c[1]))]="forest"
 return active(e)
func gun_case():
 var e=small(["art_fr_Pellé0","fr_9","qg_fr_Pellé","pru_36","fr_7","fr_10","fr_14"],[[22,6],[23,3],[21,1],[22,11],[11,5],[13,10],[18,6]])
 e.state.units[0].deployed=true;return active(e)
func relief_case92():
 var e=small(["fr_9","fr_10","qg_fr_Pellé","art_pr_Schachtmeyer0","art_pr_Gersdorff0","art_pr_Sandrart0","art_pr_Sandrart1","fr_7","fr_14"],[[13,10],[12,9],[11,8],[13,15],[15,14],[16,12],[17,11],[11,5],[18,6]])
 e.state.units[0].strength=1300;e.state.units[0].casualties=700
 for n in [3,4,5,6]:e.state.units[n].deployed=true
 for c in [[12,9],[12,8],[11,9],[13,8]]:e.pack.map.tiles[e.index(Vector2i(c[0],c[1]))]="forest"
 return active(e)
func source_case():
 return active(small(["fr_9","qg_fr_Pellé","pru_36","fr_7","fr_10","fr_14","fr_8"],[[7,4],[8,0],[4,2],[11,5],[13,10],[18,6],[7,3]]))
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var e=cavalry();var t=planning(e);var p=t.e;var b=t.b;var d=t.d;var state=p.state.duplicate(true);var pack=p.pack.duplicate(true);var occ=p.planning_occupants.duplicate()
 check(e.validate(e.state) and Safe92.local(p,0) and not Guard.local(p,0),"the real human-game sortie sector six hexes from Niederwald is covered beyond the old radius")
 var loss=Safe92.Fire.expected_loss(p,1,0)+Safe92.Fire.expected_loss(p,2,0)
 check(is_equal_approx(Safe92.incoming(p,0),loss*2.0),"observed deployed Krupp guns each receive their native two-volley forecast, not an invented damage multiplier")
 check(p.state==state and p.pack==pack and p.planning_occupants==occ,"volley forecasts restore all AP, variance, states and occupancy")
 p.state.units[1].deployed=false
 check(Safe92.incoming(p,0)<loss*2.0,"an undeployed gun must pay its real deployment before its next forecast salvos")
 p.state.units[1].deployed=true
 check(Safe92.extraction(p,0,0).is_empty(),"no free extraction exists with zero AP")
 var view=observed(e);var before=view.duplicate(true);var brain=fixed();var a=brain.choose(view)
 check(a.kind=="assault" and a.target=="art_pr_Gersdorff0" and brain.french_hard_brain is H92 and view==before,"safe paid extraction allows a native charge rather than banning cavalry")
 var ap=int(e.state.units[0].ap)
 check(dispatch(e,a) and e.state.units[0].ap==ap-8 and e.validate(e.state),"charge remains exactly two AP with unchanged native combat")
 check(e.state.units[1].strength>0 and e.state.units[1].morale=="stable","a repelled gun can survive without a forced rout")
 a=brain.choose(observed(e));check(a.kind=="move" and a.get("v92_cavalry_extract",false),"actual next controller decision spends remaining AP leaving retaliatory gunfire")
 if a.kind!="move":quit(1);return
 ap=int(e.state.units[0].ap);var cost=e.path_cost(a.path,0)
 check(dispatch(e,a) and e.state.units[0].ap==ap-cost and e.validate(e.state),"actual extraction pays a legal native route without new movement rules")
 t=planning(e);check(Safe92.fire_safe(t.e,0) and not e.state.units[0].encircled,"extraction reduces predicted fire below the existing major-loss threshold with an open route")
 e=cavalry();t=planning(e);p=t.e;state=p.state.duplicate(true);pack=p.pack.duplicate(true);occ=p.planning_occupants.duplicate()
 Safe92.permits(p,0,{"kind":"assault","unit":"fr_30","target":"art_pr_Gersdorff0"})
 check(p.state==state and p.pack==pack and p.planning_occupants==occ,"success/failure and extraction forecasts restore deployed guns, troops, PA and every occupancy")
 e=ambush();t=planning(e)
 check(Safe92.fallback(t.e,0)==Guard.fallback(t.e,0),"ranked native safety forecasts preserve exhaustive fallback choice and tie order")
 e=group_case();t=planning(e);p=t.e;b=t.b;d=t.d;state=p.state.duplicate(true);occ=p.planning_occupants.duplicate()
 check(b.Groups92.warned(p,d,0) and b.Groups92.screens(p,d).has("fr_14"),"closing flank retains a connected regiment of the same formation as a withdrawal screen")
 a=b.Groups92.withdrawal(p,d)
 check(a.get("v92_group_withdrawal",false) and p.state==state and p.planning_occupants==occ,"coordinated withdrawal finds a covered regrouping point without modifying its observation")
 brain=fixed();a=brain.choose(observed(e))
 if a.kind=="fire":check(dispatch(e,a),"optional covering volley actually pays its AP");a=brain.choose(observed(e))
 check(a.kind=="move" and e.distance(int(a.path[-1]),e.unit_cell(e.state.units[1]))<=2 and e.pack.map.tiles[int(a.path[-1])]=="forest","active Hard controller preserves a covered local fallback before optional broader regrouping")
 if a.kind!="move":quit(1);return
 ap=int(e.state.units[0].ap);cost=e.path_cost(a.path,0)
 check(dispatch(e,a) and e.state.units[0].ap==ap-cost and e.validate(e.state),"group withdrawal is paid and keeps the original troops and HQ")
 var link=H92.Groups92.Support.strict_report(e,0,H92.Groups92.Support.strict_networks(e,0))
 check(link.command_ok and link.supply_ok and not link.encircled and e.state.units[1].cell==[15,5],"regrouping retains both real networks and its stationary covering regiment")
 e=source_case();t=planning(e);p=t.e;state=p.state.duplicate(true);occ=p.planning_occupants.duplicate();a=t.b.Groups92.source_watch(p,t.d)
 check(a.get("v92_source_watch",false) and p.state==state and p.planning_occupants==occ,"observed rear approach triggers a real source screen without waiting for turn thirteen")
 var actor=e.unit_index(a.get("unit",""));ap=int(e.state.units[actor].ap);cost=e.path_cost(a.path,actor)
 check(dispatch(e,a) and e.state.units[actor].ap==ap-cost and e.state.units[actor].ap>=int(e.weapon(actor).ap),"source screen retains a full rifle volley and pays the move")
 check(e.state.units[3].cell==[11,5] and e.state.units[4].cell==[13,10] and e.state.units[5].cell==[18,6],"source protection strips none of the three held objective garrisons")
 e=gun_case();t=planning(e);p=t.e;state=p.state.duplicate(true);occ=p.planning_occupants.duplicate();a=t.b.Help92.escort(p,t.d)
 check(a.get("v92_gun_escort",false) and p.state==state and p.planning_occupants==occ,"unescorted productive gun gets a reachable infantry screen with all planning state restored")
 actor=e.unit_index(a.get("unit",""));ap=int(e.state.units[actor].ap);cost=e.path_cost(a.path,actor)
 check(dispatch(e,a) and e.state.units[actor].ap==ap-cost and e.state.units[actor].ap>=int(e.weapon(actor).ap) and e.validate(e.state),"escort is paid and preserves one rifle salvo")
 t=planning(e);check(t.b.Help92.Infantry.screen(t.e,t.d,0,t.e.unit_cell(t.e.state.units[0])),"arrived escort provides a real infantry screen to the battery")
 e=gun_case();brain=fixed();a=brain.choose(observed(e));var gun_at=e.state.units[0].cell.duplicate()
 check(a.kind=="fire" and a.unit=="art_fr_Pellé0" and dispatch(e,a) and e.state.units[0].ap==4,"productive Pellé battery fires first at the unchanged three-AP cost")
 a=brain.choose(observed(e));check(a.get("v92_gun_escort",false) and dispatch(e,a) and e.state.units[0].cell==gun_at and e.state.units[0].deployed,"active controller moves the escort while retaining the productive gun's firing position")
 e=relief_case92();t=planning(e);p=t.e;state=p.state.duplicate(true);occ=p.planning_occupants.duplicate();a=t.b.Help92.early_relief(p,t.d)
 check(not t.b.Positions84.Relief.exhausted(p,0) and a.get("v92_early_relief",false),"projected multiple salvos trigger relief before the existing defender is exhausted")
 check(p.state==state and p.planning_occupants==occ,"relief forecast restores positions, replacement strengths and native occupancy")
 brain=fixed();a=brain.choose(observed(e));check(a.get("v92_early_relief",false) and dispatch(e,a) and e.validate(e.state),"active controller actually pays the endangered garrison's covered relief")
 var store=Store.new("user://v92_relief.json","v92");var loaded=Rules.new(e.pack)
 check(store.save_game(e) and store.load_game(loaded) and JSON.parse_string(JSON.stringify(e.state))==JSON.parse_string(JSON.stringify(loaded.state)),"half-completed relief roundtrips the unchanged full save schema")
 a=fixed().choose(observed(loaded));check(a.kind=="move" and a.unit=="fr_10" and dispatch(loaded,a) and loaded.state.units[1].cell==[13,10],"fresh controller after save/load immediately fills Wœrth with the real paid replacement")
 e=relief_case92();e.state.units[1].ap=2;t=planning(e)
 check(t.b.Help92.early_relief(t.e,t.d).is_empty(),"no preventive relief removes a garrison if its replacement cannot actually afford entry")
 e=gun_case();e.state.ai_difficulty="medium";view=observed(e);var normal=load("res://war_engine/ai/v75_normal_ai.gd").new();normal.profiles=profiles
 check(fixed().choose(view)==normal.choose(view) and is_equal_approx(e.french_fire_received_factor(),.85),"Normal decisions stay V75 with fifteen-percent fire protection")
 e.state.ai_difficulty="hard";check(is_equal_approx(e.french_fire_received_factor(),.75) and int(e.weapon(1).range)==4,"Hard retains twenty-five percent and Chassepot four-hex range")
 view=e.observation(0,[]);view.state.units=view.state.units.filter(func(u):return int(u.side)==0);view.pack.units=view.state.units.duplicate(true);before=view.duplicate(true);a=fixed().choose(view)
 check(a.kind not in ["fire","assault"] and view==before,"new tactical helpers do not read hidden enemies or mutate authorized information")
 check(ProjectSettings.get_setting("application/config/version")=="0.8.94.2" and int(ProjectSettings.get_setting("application/config/android_version_code"))==45,"delivery identifies V94.2/code45; archived V92 policy contract stays executable")
 print("V92 COORDINATED FRENCH DEFENCE ",checks-failures,"/",checks);quit(1 if failures else 0)
