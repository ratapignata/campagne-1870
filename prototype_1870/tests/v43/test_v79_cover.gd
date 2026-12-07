extends "res://tests/v43/test_v79.gd"
const PreCover=preload("res://tests/reference_v79_precover/french_hard_v79.gd")
func bot():
 # This fixture asserts the exact V79 decision fork, not V80's new mission
 # ordering. V80's real corridor/cover behaviour is exercised in test_v75.
 var b=load("res://war_engine/ai/french_hard_v79.gd").new();b.profiles=profiles;return b
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 # Actual first decision fork in a synthetic twenty-turn native simulation.
 # It is neither the user's save nor a reconstruction of human actions.
 var fixture=JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/v79/rearguard_T8.json"))
 var e=Rules.new(fixture.pack,fixture.state.duplicate(true));e.normalize()
 check(e.validate(e.state) and e.state.turn==8 and fixture.verified_native_prefix_orders==275,"T8 checkpoint follows 275 verified native synthetic orders")
 var view=e.observation(0);var snapshot=view.duplicate(true);var former_brain=PreCover.new();former_brain.profiles=profiles
 var old=former_brain.choose(view);var action=bot().choose(view)
 print("T8 COVER ",old," -> ",action)
 check(JSON.parse_string(JSON.stringify(old))==fixture.old_order and action==fixture.new_order,"actual controller fires before the recorded former withdrawal")
 check(view==snapshot,"both controllers preserve the caller observation")
 var n=e.unit_index(action.unit);var j=e.unit_index(action.target);var ap=int(e.state.units[n].ap);var cost=e.path_cost(old.path,n);var shot=int(e.weapon(n).ap)
 check(e.fire_status(n,j)=="ok" and ap>=shot+cost,"real rifle opportunity and full original escape fit the native PA budget")
 var pd=planning(e);var p=pd[0];var d=pd[1];var state=p.state.duplicate(true);var pack=p.pack.duplicate(true);var occupants=p.planning_occupants.duplicate();var zones=d.assault_zones.duplicate(true)
 check(Plan79.covering_volley(p,d,old)==action and p.state==state and p.pack==pack and p.planning_occupants==occupants and d.assault_zones==zones,"cover forecast preserves all native planning fields and caches")
 var move_first=Rules.new(e.pack,e.state.duplicate(true));move_first.normalize()
 check(dispatch(move_first,old) and move_first.validate(move_first.state),"former move also remains a legal native alternative")
 print("OLD NEXT FIRE ",move_first.fire_status(n,j))
 check(dispatch(e,action) and e.state.units[n].ap==ap-shot and e.validate(e.state),"cover volley inflicts real losses and pays its actual rifle cost")
 var next=bot().choose(e.observation(0));print("AFTER COVER ",next)
 check(next.kind=="move" and next.unit==old.unit and dispatch(e,next) and e.validate(e.state),"actual next decision revalidates and executes the retreat")
 check(e.state.units[n].ap==ap-shot-e.path_cost(next.path,n) and e.state.units[n].cell!=fixture.state.units[n].cell,"retreat spends its real movement cost without restoring PA")
 # Save a fresh canonical native snapshot after the two actions.
 e.state=JSON.parse_string(JSON.stringify(e.state));e.normalize();var store=Store.new("user://v79_cover.json","v79_cover");var loaded=Rules.new(e.pack)
 check(store.save_game(e) and store.load_game(loaded) and e.state==loaded.state,"cover and retreat roundtrip without introducing a save field")
 check(bot().choose(e.observation(0))==bot().choose(loaded.observation(0)),"same next decision after saving the completed cover retreat")
 # The helper cannot spend the reserved retreat budget or displace a counter.
 pd=planning(Rules.new(fixture.pack,fixture.state.duplicate(true)));p=pd[0];d=pd[1];n=p.unit_index(old.unit)
 var counter=old.duplicate(true);counter.counter_target="pru_42"
 check(Plan79.covering_volley(p,d,counter).is_empty(),"existing explicit counterattack mission is preserved")
 p.state.units[n].ap=shot+cost-1
 check(Plan79.covering_volley(p,d,old).is_empty(),"one quarter PA short forbids fire before withdrawal")
 p.state.units[n].ap=ap;p.state.units[n].morale="routed"
 check(Plan79.covering_volley(p,d,old).is_empty(),"a routed formation cannot fire instead of retreating")
 # Separate native command-limited example: the shot is lost after moving
 # beyond four hexes, but a paid three-PA fire-then-move really works.
 e=small(["fr_9","qg_fr_Pellé","pru_36"],[[10,13],[10,2],[10,17]]);e.end_side();e.end_side()
 pd=planning(e);p=pd[0];d=pd[1];var path=[p.unit_cell(p.state.units[0]),p.index(Vector2i(10,12))];var move={"kind":"move","unit":"fr_9","path":path};action=Plan79.covering_volley(p,d,move)
 check(not e.state.units[0].command_ok and e.state.units[0].ap==12 and not action.is_empty(),"native three-PA unit finds an affordable four-hex covering volley")
 move_first=Rules.new(e.pack,e.state.duplicate(true));move_first.normalize()
 check(dispatch(move_first,move) and move_first.fire_status(0,2)!="ok","moving first actually loses this legal rifle opportunity")
 check(dispatch(e,action) and dispatch(e,move) and e.state.units[0].ap==0 and e.validate(e.state),"two-PA shot and one-PA retreat both execute with no free action")
 print("V79 COVERING VOLLEY ",checks-failures,"/",checks);quit(1 if failures else 0)
