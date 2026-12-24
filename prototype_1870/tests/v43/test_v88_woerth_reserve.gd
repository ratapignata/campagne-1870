extends "res://tests/v43/test_v88_defence.gd"

func _initialize():
 var raw=FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json");data=JSON.parse_string(raw);profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var fixture=JSON.parse_string(FileAccess.get_file_as_string("res://tests/v43/fixtures/v88_reserve_prefix.json"));var e=Rules.new(data);e.new_game(1,"hard");e.state.seed=int(fixture.seed);e.state.ai_style=int(fixture.style)
 check(data.save_migrations.has(fixture.pack_hash) and data.weapons.chassepot.reaction_range==4,"V93 accepts the recorded scenario fingerprint with the explicitly authorized four-hex reaction")
 for a in fixture.actions:check(dispatch(e,a) and e.validate(e.state),"recorded native first-turn order reconstructs the regression prefix")
 var n=e.unit_index("fr_5");var town=e.index(Vector2i(13,10))
 check(int(e.state.turn)==2 and int(e.state.side)==0 and e.state.units[n].cell==[13,4],"known central fresh reserve starts at its real turn-two position")
 var brain=bot();var moved=false
 for step in range(160):
  var view=e.observation(0);var original=view.duplicate(true);var action=brain.choose(view);var budget=int(e.state.units[n].ap);var start=e.unit_cell(e.state.units[n]);var cost=e.path_cost(action.path,n) if action.kind=="move" and action.unit=="fr_5" else 0
  check(view==original and dispatch(e,action) and e.validate(e.state),"reserve decision remains observation-immutable and natively legal")
  if action.kind=="move" and action.unit=="fr_5":
   check(not action.has("v88_wood"),"central Wœrth relief reserve is not diverted to distant Niederwald woods")
   check(e.state.units[n].ap==budget-cost,"central reserve pays its actual native movement")
   check(e.distance(e.unit_cell(e.state.units[n]),town)<e.distance(start,town) and e.distance(e.unit_cell(e.state.units[n]),town)<=3,"healthy reserve stages within actual Wœrth relief distance")
   moved=true;break
  if action.kind=="end":break
 check(moved,"whole-scenario regression reproduces and repairs the missing central reserve")
 print("V88 WOERTH RELIEF RESERVE ",checks-failures,"/",checks);quit(1 if failures else 0)

# Acquired Wœrth/nearby-wood behaviour is exercised through the active router.
func bot():
 var a=AI.new();a.profiles=profiles;return a
