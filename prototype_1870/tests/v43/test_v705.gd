extends "res://tests/v43/test_v701.gd"
const Reference704=preload("res://tests/reference_v704/tactical_ai.gd")
func former():
 var brain=Reference704.new();brain.profiles=profiles;return brain
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var cases=[]
 var gun=small(["art_fr_Pellé0","fr_7","pru_36","pru_37","qg_fr_Pellé"],[[10,1],[9,3],[11,5],[10,6],[9,0]])
 gun.state.units[0].deployed=true;gun.pack.map.tiles[gun.unit_cell(gun.state.units[2])]="village";gun.state.units[2].entrenched=true;cases.append(gun)
 cases.append(masked())
 var critical=small(["art_fr_Pellé0","pru_36","qg_fr_Pellé"],[[10,2],[11,6],[9,1]])
 critical.state.units[0].deployed=true;critical.state.units[0].ammo_level=2;cases.append(critical)
 cases.append(small(["fr_8","fr_7","fr_9","fr_14","fr_6","pru_36","qg_fr_Pellé"],[[10,4],[11,5],[13,10],[18,6],[10,5],[10,8],[11,2]]))
 cases.append(small(["fr_9","fr_7","fr_14","qg_fr_Pellé","pru_36"],[[13,8],[11,5],[18,6],[11,3],[13,12]]))
 var full=Rules.new(data);full.state=JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/v701/v70_ai_T8.json"));full.normalize();cases.append(full)
 var lane_observed=false
 for style in [0,1]:
  for index in range(cases.size()):
   var base=cases[index];var e=Rules.new(base.pack,base.state.duplicate(true));e.normalize();e.state.ai_difficulty="medium";e.state.ai_style=style
   var current=bot();var reference=former()
   for step in range(6 if index<5 else 1):
    var view=observed(e);var before=view.duplicate(true);var old_view=view.duplicate(true);old_view.state.ai_difficulty="hard"
    var expected=reference.choose(old_view);var action=current.choose(view)
    check(action==expected and current.relocation==reference.relocation,"French Normal exactly reproduces V70.4 Hard order and continuation")
    check(view==before and dispatch(e,action) and e.validate(e.state),"Normal order is native-legal and planning does not mutate observation")
    check(e.state.ai_difficulty=="medium","native game and save difficulty remain Normal")
    if current.relocation.get("kind","")=="rifle_lane":lane_observed=true
    if action.kind=="end":break
 check(lane_observed,"parity includes a real move-and-fire infantry continuation")
 var changed=bot();changed.profiles=profiles.duplicate(true);changed.profiles.hard.fire=9999
 var e=small(["fr_9","pru_36","qg_fr_Pellé"],[[11,5],[11,8],[10,2]]);e.pack.map.tiles[e.unit_cell(e.state.units[0])]="village"
 var view=observed(e);view.state.ai_difficulty="medium";var ref_view=view.duplicate(true);ref_view.state.ai_difficulty="hard"
 check(changed.choose(view)==former().choose(ref_view) and changed.french_normal_brain.profiles==profiles,"future Hard settings cannot alter frozen V70.4 Normal")
 for side in [0,1]:
  for mode in ["medium","hard"]:
   if side==0:continue # V75 deliberately strengthens French Hard; Normal parity is verified above.
   e=small(["art_fr_Pellé0","fr_7","pru_36","pru_37","qg_fr_Pellé","qg_pr_Sandrart"],[[10,5],[11,5],[10,8],[12,8],[9,2],[11,12]])
   e.state.side=side;e.state.ai_difficulty=mode;e.state.units[0].deployed=true
   for u in e.state.units:u.done=false
   var current=bot();var reference=former()
   for step in range(6):
    var known=[]
    for n in range(e.state.units.size()):
     if int(e.state.units[n].side)!=side:known.append(n)
    view=e.observation(side,known);var before=view.duplicate(true);var a=current.choose(view);var b=reference.choose(view)
    check(a==b and current.relocation==reference.relocation and view==before,"both Prussian policies retain V70.4 decisions")
    check(dispatch(e,a) and e.validate(e.state),"preserved policy uses native actions")
    if a.kind=="end":break
 e=Rules.new(data);e.new_game(1,"medium");var store=Store.new("user://v705.json","v705");var loaded=Rules.new(data)
 check(store.save_game(e) and store.load_game(loaded) and e.state==loaded.state,"Normal mode and complete state survive save/load")
 var a=bot().choose(e.observation(0));var b=bot().choose(loaded.observation(0))
 check(a==b,"resumed Normal game chooses the same order")
 print("V70.5 NORMAL V70.4 ",checks-failures,"/",checks);quit(1 if failures else 0)
